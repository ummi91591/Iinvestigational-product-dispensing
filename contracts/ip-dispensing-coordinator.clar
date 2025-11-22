;; IP Dispensing Coordinator Contract
;; Manages investigational product dispensing for clinical trials

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-insufficient-inventory (err u105))
(define-constant err-expired-product (err u106))
(define-constant err-protocol-violation (err u107))
(define-constant err-blinding-violation (err u108))
(define-constant err-subject-not-eligible (err u109))

;; Data Variables
(define-data-var product-counter uint u0)
(define-data-var dispensing-counter uint u0)
(define-data-var subject-counter uint u0)
(define-data-var protocol-id (string-ascii 50) "")
(define-data-var study-active bool false)

;; Data Maps

;; Investigational Product Registry
(define-map investigational-products
  { product-id: uint }
  {
    product-code: (string-ascii 50),
    lot-number: (string-ascii 30),
    expiration-date: uint,
    quantity-received: uint,
    quantity-dispensed: uint,
    quantity-returned: uint,
    quantity-destroyed: uint,
    storage-condition: (string-ascii 50),
    is-blinded: bool,
    registered-at: uint,
    registered-by: principal
  }
)

;; Subject Registry
(define-map subjects
  { subject-id: uint }
  {
    subject-number: (string-ascii 20),
    randomization-code: (string-ascii 30),
    treatment-arm: (optional (string-ascii 30)),
    enrollment-date: uint,
    is-active: bool,
    site-id: (string-ascii 20),
    enrolled-by: principal
  }
)

;; Dispensing Records
(define-map dispensing-records
  { dispensing-id: uint }
  {
    product-id: uint,
    subject-id: uint,
    visit-number: uint,
    quantity-dispensed: uint,
    dispensing-date: uint,
    dispensed-by: principal,
    lot-number: (string-ascii 30),
    expiration-date: uint,
    protocol-compliant: bool,
    notes: (string-ascii 200)
  }
)

;; Return Records
(define-map return-records
  { return-id: uint }
  {
    dispensing-id: uint,
    product-id: uint,
    subject-id: uint,
    quantity-returned: uint,
    return-date: uint,
    return-reason: (string-ascii 100),
    returned-by: principal
  }
)

;; Authorized Personnel
(define-map authorized-personnel
  { user: principal }
  {
    role: (string-ascii 30),
    site-id: (string-ascii 20),
    authorized-at: uint,
    is-active: bool
  }
)

;; Protocol Parameters
(define-map protocol-parameters
  { parameter-key: (string-ascii 50) }
  { parameter-value: (string-ascii 100) }
)

;; Unblinding Log
(define-map unblinding-events
  { event-id: uint }
  {
    subject-id: uint,
    unblinded-at: uint,
    unblinded-by: principal,
    reason: (string-ascii 200),
    authorization-code: (string-ascii 50)
  }
)

(define-data-var unblinding-counter uint u0)
(define-data-var return-counter uint u0)

;; Authorization Functions

(define-read-only (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-read-only (is-authorized (user principal))
  (match (map-get? authorized-personnel { user: user })
    personnel (get is-active personnel)
    false
  )
)

(define-public (authorize-personnel (user principal) (role (string-ascii 30)) (site-id (string-ascii 20)))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set authorized-personnel
      { user: user }
      {
        role: role,
        site-id: site-id,
        authorized-at: block-height,
        is-active: true
      }
    ))
  )
)

(define-public (revoke-authorization (user principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? authorized-personnel { user: user })
      personnel (ok (map-set authorized-personnel
        { user: user }
        (merge personnel { is-active: false })
      ))
      err-not-found
    )
  )
)

;; Study Management Functions

(define-public (initialize-study (protocol (string-ascii 50)))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set protocol-id protocol)
    (var-set study-active true)
    (ok true)
  )
)

(define-public (set-protocol-parameter (key (string-ascii 50)) (value (string-ascii 100)))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set protocol-parameters { parameter-key: key } { parameter-value: value }))
  )
)

;; Product Management Functions

(define-public (register-investigational-product
  (product-code (string-ascii 50))
  (lot-number (string-ascii 30))
  (expiration-date uint)
  (quantity uint)
  (storage-condition (string-ascii 50))
  (is-blinded bool)
  )
  (let
    (
      (product-id (+ (var-get product-counter) u1))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (> quantity u0) err-invalid-input)
    (var-set product-counter product-id)
    (ok (map-set investigational-products
      { product-id: product-id }
      {
        product-code: product-code,
        lot-number: lot-number,
        expiration-date: expiration-date,
        quantity-received: quantity,
        quantity-dispensed: u0,
        quantity-returned: u0,
        quantity-destroyed: u0,
        storage-condition: storage-condition,
        is-blinded: is-blinded,
        registered-at: block-height,
        registered-by: tx-sender
      }
    ))
  )
)

(define-public (enroll-subject
  (subject-number (string-ascii 20))
  (randomization-code (string-ascii 30))
  (site-id (string-ascii 20))
  (treatment-arm (optional (string-ascii 30)))
  )
  (let
    (
      (subject-id (+ (var-get subject-counter) u1))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (var-set subject-counter subject-id)
    (ok (map-set subjects
      { subject-id: subject-id }
      {
        subject-number: subject-number,
        randomization-code: randomization-code,
        treatment-arm: treatment-arm,
        enrollment-date: block-height,
        is-active: true,
        site-id: site-id,
        enrolled-by: tx-sender
      }
    ))
  )
)

;; Dispensing Functions

(define-public (dispense-product
  (product-id uint)
  (subject-id uint)
  (visit-number uint)
  (quantity uint)
  (notes (string-ascii 200))
  )
  (let
    (
      (dispensing-id (+ (var-get dispensing-counter) u1))
      (product (unwrap! (map-get? investigational-products { product-id: product-id }) err-not-found))
      (subject (unwrap! (map-get? subjects { subject-id: subject-id }) err-not-found))
      (available-quantity (- (- (+ (get quantity-received product) (get quantity-returned product)) 
                              (get quantity-dispensed product)) 
                           (get quantity-destroyed product)))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (get is-active subject) err-subject-not-eligible)
    (asserts! (>= available-quantity quantity) err-insufficient-inventory)
    (asserts! (> (get expiration-date product) block-height) err-expired-product)
    (asserts! (> quantity u0) err-invalid-input)
    
    ;; Update product inventory
    (map-set investigational-products
      { product-id: product-id }
      (merge product { quantity-dispensed: (+ (get quantity-dispensed product) quantity) })
    )
    
    ;; Create dispensing record
    (var-set dispensing-counter dispensing-id)
    (ok (map-set dispensing-records
      { dispensing-id: dispensing-id }
      {
        product-id: product-id,
        subject-id: subject-id,
        visit-number: visit-number,
        quantity-dispensed: quantity,
        dispensing-date: block-height,
        dispensed-by: tx-sender,
        lot-number: (get lot-number product),
        expiration-date: (get expiration-date product),
        protocol-compliant: true,
        notes: notes
      }
    ))
  )
)

(define-public (record-product-return
  (dispensing-id uint)
  (product-id uint)
  (subject-id uint)
  (quantity uint)
  (reason (string-ascii 100))
  )
  (let
    (
      (return-id (+ (var-get return-counter) u1))
      (product (unwrap! (map-get? investigational-products { product-id: product-id }) err-not-found))
      (dispensing (unwrap! (map-get? dispensing-records { dispensing-id: dispensing-id }) err-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-eq (get product-id dispensing) product-id) err-invalid-input)
    (asserts! (is-eq (get subject-id dispensing) subject-id) err-invalid-input)
    (asserts! (<= quantity (get quantity-dispensed dispensing)) err-invalid-input)
    
    ;; Update product inventory
    (map-set investigational-products
      { product-id: product-id }
      (merge product { quantity-returned: (+ (get quantity-returned product) quantity) })
    )
    
    ;; Create return record
    (var-set return-counter return-id)
    (ok (map-set return-records
      { return-id: return-id }
      {
        dispensing-id: dispensing-id,
        product-id: product-id,
        subject-id: subject-id,
        quantity-returned: quantity,
        return-date: block-height,
        return-reason: reason,
        returned-by: tx-sender
      }
    ))
  )
)

(define-public (emergency-unblind
  (subject-id uint)
  (reason (string-ascii 200))
  (authorization-code (string-ascii 50))
  )
  (let
    (
      (event-id (+ (var-get unblinding-counter) u1))
      (subject (unwrap! (map-get? subjects { subject-id: subject-id }) err-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (var-set unblinding-counter event-id)
    (ok (map-set unblinding-events
      { event-id: event-id }
      {
        subject-id: subject-id,
        unblinded-at: block-height,
        unblinded-by: tx-sender,
        reason: reason,
        authorization-code: authorization-code
      }
    ))
  )
)

(define-public (destroy-product (product-id uint) (quantity uint) (reason (string-ascii 100)))
  (let
    (
      (product (unwrap! (map-get? investigational-products { product-id: product-id }) err-not-found))
      (available-quantity (- (- (+ (get quantity-received product) (get quantity-returned product)) 
                              (get quantity-dispensed product)) 
                           (get quantity-destroyed product)))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (>= available-quantity quantity) err-insufficient-inventory)
    (ok (map-set investigational-products
      { product-id: product-id }
      (merge product { quantity-destroyed: (+ (get quantity-destroyed product) quantity) })
    ))
  )
)

;; Read-Only Functions

(define-read-only (get-product-details (product-id uint))
  (map-get? investigational-products { product-id: product-id })
)

(define-read-only (get-subject-details (subject-id uint))
  (map-get? subjects { subject-id: subject-id })
)

(define-read-only (get-dispensing-record (dispensing-id uint))
  (map-get? dispensing-records { dispensing-id: dispensing-id })
)

(define-read-only (get-return-record (return-id uint))
  (map-get? return-records { return-id: return-id })
)

(define-read-only (get-personnel-info (user principal))
  (map-get? authorized-personnel { user: user })
)

(define-read-only (get-protocol-parameter (key (string-ascii 50)))
  (map-get? protocol-parameters { parameter-key: key })
)

(define-read-only (get-available-inventory (product-id uint))
  (match (map-get? investigational-products { product-id: product-id })
    product (ok (- (- (+ (get quantity-received product) (get quantity-returned product)) 
                    (get quantity-dispensed product)) 
                 (get quantity-destroyed product)))
    err-not-found
  )
)

(define-read-only (get-study-status)
  {
    protocol-id: (var-get protocol-id),
    is-active: (var-get study-active),
    total-products: (var-get product-counter),
    total-subjects: (var-get subject-counter),
    total-dispensings: (var-get dispensing-counter)
  }
)

(define-read-only (verify-subject-eligibility (subject-id uint))
  (match (map-get? subjects { subject-id: subject-id })
    subject (ok (get is-active subject))
    err-not-found
  )
)

(define-read-only (check-product-expiration (product-id uint))
  (match (map-get? investigational-products { product-id: product-id })
    product (ok (> (get expiration-date product) block-height))
    err-not-found
  )
)

(define-read-only (get-unblinding-event (event-id uint))
  (map-get? unblinding-events { event-id: event-id })
)


;; title: ip-dispensing-coordinator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

