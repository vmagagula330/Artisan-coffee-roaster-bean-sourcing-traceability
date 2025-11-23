;; Coffee Sourcing Tracer Contract
;; Tracks bean origins, verifies farmer payments, documents trade relationships,
;; ensures ethical sourcing, and provides consumer transparency

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-invalid-params (err u105))

;; Data Variables
(define-data-var origin-nonce uint u0)
(define-data-var payment-nonce uint u0)
(define-data-var trade-relationship-nonce uint u0)
(define-data-var shipment-nonce uint u0)

;; Data Maps

;; Coffee Origin Records
(define-map coffee-origins
  { origin-id: uint }
  {
    roaster: principal,
    farm-name: (string-ascii 100),
    country: (string-ascii 50),
    region: (string-ascii 50),
    altitude: uint,
    variety: (string-ascii 50),
    processing-method: (string-ascii 50),
    harvest-date: uint,
    lot-number: (string-ascii 50),
    quantity-kg: uint,
    verified: bool,
    created-at: uint
  }
)

;; Farmer Payment Records
(define-map farmer-payments
  { payment-id: uint }
  {
    origin-id: uint,
    roaster: principal,
    farmer: principal,
    amount: uint,
    payment-date: uint,
    payment-reference: (string-ascii 100),
    verified: bool,
    notes: (string-ascii 200)
  }
)

;; Trade Relationships
(define-map trade-relationships
  { relationship-id: uint }
  {
    roaster: principal,
    farmer: principal,
    farm-name: (string-ascii 100),
    established-date: uint,
    total-transactions: uint,
    total-amount-paid: uint,
    active: bool,
    certification: (string-ascii 100)
  }
)

;; Supply Chain Shipments
(define-map shipments
  { shipment-id: uint }
  {
    origin-id: uint,
    departure-date: uint,
    arrival-date: uint,
    carrier: (string-ascii 100),
    tracking-number: (string-ascii 100),
    destination: (string-ascii 100),
    status: (string-ascii 20)
  }
)

;; Roaster verification mapping
(define-map verified-roasters
  { roaster: principal }
  { verified: bool, verification-date: uint }
)

;; Farmer verification mapping
(define-map verified-farmers
  { farmer: principal }
  { verified: bool, verification-date: uint }
)

;; Public Functions

;; Register a new coffee origin
(define-public (register-coffee-origin
    (farm-name (string-ascii 100))
    (country (string-ascii 50))
    (region (string-ascii 50))
    (altitude uint)
    (variety (string-ascii 50))
    (processing-method (string-ascii 50))
    (harvest-date uint)
    (lot-number (string-ascii 50))
    (quantity-kg uint)
  )
  (let
    (
      (origin-id (+ (var-get origin-nonce) u1))
    )
    (asserts! (> quantity-kg u0) err-invalid-params)
    (asserts! (> altitude u0) err-invalid-params)
    
    (map-set coffee-origins
      { origin-id: origin-id }
      {
        roaster: tx-sender,
        farm-name: farm-name,
        country: country,
        region: region,
        altitude: altitude,
        variety: variety,
        processing-method: processing-method,
        harvest-date: harvest-date,
        lot-number: lot-number,
        quantity-kg: quantity-kg,
        verified: false,
        created-at: block-height
      }
    )
    
    (var-set origin-nonce origin-id)
    (ok origin-id)
  )
)

;; Record a farmer payment
(define-public (record-farmer-payment
    (origin-id uint)
    (farmer principal)
    (amount uint)
    (payment-reference (string-ascii 100))
    (notes (string-ascii 200))
  )
  (let
    (
      (payment-id (+ (var-get payment-nonce) u1))
      (origin (unwrap! (map-get? coffee-origins { origin-id: origin-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get roaster origin)) err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)
    
    (map-set farmer-payments
      { payment-id: payment-id }
      {
        origin-id: origin-id,
        roaster: tx-sender,
        farmer: farmer,
        amount: amount,
        payment-date: block-height,
        payment-reference: payment-reference,
        verified: false,
        notes: notes
      }
    )
    
    (var-set payment-nonce payment-id)
    (ok payment-id)
  )
)

;; Establish trade relationship
(define-public (establish-trade-relationship
    (farmer principal)
    (farm-name (string-ascii 100))
    (certification (string-ascii 100))
  )
  (let
    (
      (relationship-id (+ (var-get trade-relationship-nonce) u1))
    )
    (map-set trade-relationships
      { relationship-id: relationship-id }
      {
        roaster: tx-sender,
        farmer: farmer,
        farm-name: farm-name,
        established-date: block-height,
        total-transactions: u0,
        total-amount-paid: u0,
        active: true,
        certification: certification
      }
    )
    
    (var-set trade-relationship-nonce relationship-id)
    (ok relationship-id)
  )
)

;; Update trade relationship statistics
(define-public (update-trade-relationship
    (relationship-id uint)
    (transaction-amount uint)
  )
  (let
    (
      (relationship (unwrap! (map-get? trade-relationships { relationship-id: relationship-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get roaster relationship)) err-unauthorized)
    (asserts! (get active relationship) err-unauthorized)
    
    (map-set trade-relationships
      { relationship-id: relationship-id }
      (merge relationship {
        total-transactions: (+ (get total-transactions relationship) u1),
        total-amount-paid: (+ (get total-amount-paid relationship) transaction-amount)
      })
    )
    (ok true)
  )
)

;; Record shipment information
(define-public (record-shipment
    (origin-id uint)
    (departure-date uint)
    (carrier (string-ascii 100))
    (tracking-number (string-ascii 100))
    (destination (string-ascii 100))
  )
  (let
    (
      (shipment-id (+ (var-get shipment-nonce) u1))
      (origin (unwrap! (map-get? coffee-origins { origin-id: origin-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get roaster origin)) err-unauthorized)
    
    (map-set shipments
      { shipment-id: shipment-id }
      {
        origin-id: origin-id,
        departure-date: departure-date,
        arrival-date: u0,
        carrier: carrier,
        tracking-number: tracking-number,
        destination: destination,
        status: "in-transit"
      }
    )
    
    (var-set shipment-nonce shipment-id)
    (ok shipment-id)
  )
)

;; Update shipment status
(define-public (update-shipment-status
    (shipment-id uint)
    (status (string-ascii 20))
    (arrival-date uint)
  )
  (let
    (
      (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
      (origin (unwrap! (map-get? coffee-origins { origin-id: (get origin-id shipment) }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get roaster origin)) err-unauthorized)
    
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment {
        status: status,
        arrival-date: arrival-date
      })
    )
    (ok true)
  )
)

;; Verify coffee origin (contract owner only)
(define-public (verify-origin (origin-id uint))
  (let
    (
      (origin (unwrap! (map-get? coffee-origins { origin-id: origin-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set coffee-origins
      { origin-id: origin-id }
      (merge origin { verified: true })
    )
    (ok true)
  )
)

;; Verify farmer payment (contract owner only)
(define-public (verify-payment (payment-id uint))
  (let
    (
      (payment (unwrap! (map-get? farmer-payments { payment-id: payment-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set farmer-payments
      { payment-id: payment-id }
      (merge payment { verified: true })
    )
    (ok true)
  )
)

;; Verify roaster
(define-public (verify-roaster (roaster principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set verified-roasters
      { roaster: roaster }
      { verified: true, verification-date: block-height }
    )
    (ok true)
  )
)

;; Verify farmer
(define-public (verify-farmer (farmer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set verified-farmers
      { farmer: farmer }
      { verified: true, verification-date: block-height }
    )
    (ok true)
  )
)

;; Deactivate trade relationship
(define-public (deactivate-relationship (relationship-id uint))
  (let
    (
      (relationship (unwrap! (map-get? trade-relationships { relationship-id: relationship-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get roaster relationship)) err-unauthorized)
    
    (map-set trade-relationships
      { relationship-id: relationship-id }
      (merge relationship { active: false })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get coffee origin details
(define-read-only (get-coffee-origin (origin-id uint))
  (ok (map-get? coffee-origins { origin-id: origin-id }))
)

;; Get farmer payment details
(define-read-only (get-farmer-payment (payment-id uint))
  (ok (map-get? farmer-payments { payment-id: payment-id }))
)

;; Get trade relationship details
(define-read-only (get-trade-relationship (relationship-id uint))
  (ok (map-get? trade-relationships { relationship-id: relationship-id }))
)

;; Get shipment details
(define-read-only (get-shipment (shipment-id uint))
  (ok (map-get? shipments { shipment-id: shipment-id }))
)

;; Check if roaster is verified
(define-read-only (is-roaster-verified (roaster principal))
  (ok (default-to false (get verified (map-get? verified-roasters { roaster: roaster }))))
)

;; Check if farmer is verified
(define-read-only (is-farmer-verified (farmer principal))
  (ok (default-to false (get verified (map-get? verified-farmers { farmer: farmer }))))
)

;; Get current origin nonce
(define-read-only (get-origin-count)
  (ok (var-get origin-nonce))
)

;; Get current payment nonce
(define-read-only (get-payment-count)
  (ok (var-get payment-nonce))
)

;; Get current trade relationship count
(define-read-only (get-relationship-count)
  (ok (var-get trade-relationship-nonce))
)

;; Get current shipment count
(define-read-only (get-shipment-count)
  (ok (var-get shipment-nonce))
)


;; title: coffee-sourcing-tracer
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

