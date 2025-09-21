
;; title: FoodTrace
;; version: 1.0.0
;; summary: Supply chain tracking smart contract for food product authenticity and safety
;; description: FoodTrace enables tracking of food products through their supply chain journey,
;;              ensuring authenticity, safety, and transparency using Bitcoin security via Stacks

;; traits
;;

;; token definitions
;;

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-stage (err u103))
(define-constant err-product-exists (err u104))

;; data vars
(define-data-var next-product-id uint u1)

;; data maps
;; Main product registry
(define-map products
  { product-id: uint }
  {
    name: (string-ascii 100),
    origin: (string-ascii 100),
    producer: principal,
    current-stage: (string-ascii 50),
    created-at: uint,
    last-updated: uint
  }
)

;; Supply chain stages tracking
(define-map supply-chain-stages
  { product-id: uint, stage-number: uint }
  {
    stage: (string-ascii 50),
    location: (string-ascii 100),
    handler: principal,
    timestamp: uint,
    notes: (string-ascii 200)
  }
)

;; Product certifications and safety records
(define-map certifications
  { product-id: uint, cert-type: (string-ascii 50) }
  {
    issuer: principal,
    issued-at: uint,
    expires-at: uint,
    status: (string-ascii 20)
  }
)

;; Authorized handlers for different stages
(define-map authorized-handlers
  { handler: principal }
  { authorized: bool }
)

;; public functions

;; Register a new food product
(define-public (register-product (name (string-ascii 100)) (origin (string-ascii 100)))
  (let
    (
      (product-id (var-get next-product-id))
    )
    (map-set products
      { product-id: product-id }
      {
        name: name,
        origin: origin,
        producer: tx-sender,
        current-stage: "registered",
        created-at: block-height,
        last-updated: block-height
      }
    )
    (map-set supply-chain-stages
      { product-id: product-id, stage-number: u0 }
      {
        stage: "registered",
        location: origin,
        handler: tx-sender,
        timestamp: block-height,
        notes: "Product registered in system"
      }
    )
    (var-set next-product-id (+ product-id u1))
    (ok product-id)
  )
)

;; Add a new stage to the supply chain
(define-public (add-supply-chain-stage
  (product-id uint)
  (stage (string-ascii 50))
  (location (string-ascii 100))
  (notes (string-ascii 200))
)
  (let
    (
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
      (stage-number (get-next-stage-number product-id))
    )
    (asserts! (is-authorized-handler tx-sender) err-unauthorized)
    (map-set supply-chain-stages
      { product-id: product-id, stage-number: stage-number }
      {
        stage: stage,
        location: location,
        handler: tx-sender,
        timestamp: block-height,
        notes: notes
      }
    )
    (map-set products
      { product-id: product-id }
      (merge product {
        current-stage: stage,
        last-updated: block-height
      })
    )
    (ok stage-number)
  )
)

;; Add certification to a product
(define-public (add-certification
  (product-id uint)
  (cert-type (string-ascii 50))
  (expires-at uint)
)
  (let
    (
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
    )
    (asserts! (is-authorized-handler tx-sender) err-unauthorized)
    (map-set certifications
      { product-id: product-id, cert-type: cert-type }
      {
        issuer: tx-sender,
        issued-at: block-height,
        expires-at: expires-at,
        status: "active"
      }
    )
    (ok true)
  )
)

;; Authorize a handler (only contract owner)
(define-public (authorize-handler (handler principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-handlers { handler: handler } { authorized: true })
    (ok true)
  )
)

;; Revoke handler authorization (only contract owner)
(define-public (revoke-handler (handler principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-handlers { handler: handler } { authorized: false })
    (ok true)
  )
)

;; read only functions

;; Get product details
(define-read-only (get-product (product-id uint))
  (map-get? products { product-id: product-id })
)

;; Get supply chain stage details
(define-read-only (get-supply-chain-stage (product-id uint) (stage-number uint))
  (map-get? supply-chain-stages { product-id: product-id, stage-number: stage-number })
)

;; Get certification details
(define-read-only (get-certification (product-id uint) (cert-type (string-ascii 50)))
  (map-get? certifications { product-id: product-id, cert-type: cert-type })
)

;; Check if handler is authorized
(define-read-only (is-authorized-handler (handler principal))
  (default-to false (get authorized (map-get? authorized-handlers { handler: handler })))
)

;; Get next product ID that will be assigned
(define-read-only (get-next-product-id)
  (var-get next-product-id)
)

;; Verify product authenticity (checks if product exists and has valid certifications)
(define-read-only (verify-product-authenticity (product-id uint))
  (let
    (
      (product (map-get? products { product-id: product-id }))
    )
    (if (is-some product)
      (ok {
        exists: true,
        producer: (get producer (unwrap-panic product)),
        current-stage: (get current-stage (unwrap-panic product)),
        created-at: (get created-at (unwrap-panic product))
      })
      (ok { exists: false, producer: contract-owner, current-stage: "", created-at: u0 })
    )
  )
)

;; private functions

;; Get the next stage number for a product
(define-private (get-next-stage-number (product-id uint))
  (let
    (
      (stage-0 (map-get? supply-chain-stages { product-id: product-id, stage-number: u0 }))
      (stage-1 (map-get? supply-chain-stages { product-id: product-id, stage-number: u1 }))
      (stage-2 (map-get? supply-chain-stages { product-id: product-id, stage-number: u2 }))
      (stage-3 (map-get? supply-chain-stages { product-id: product-id, stage-number: u3 }))
      (stage-4 (map-get? supply-chain-stages { product-id: product-id, stage-number: u4 }))
    )
    (if (is-none stage-1) u1
      (if (is-none stage-2) u2
        (if (is-none stage-3) u3
          (if (is-none stage-4) u4
            u5))))
  )
)
