;; StackScan Registry Contract
;; A read-only NFT collection registry on the Stacks blockchain.
;; Collections can register themselves; anyone can query collection and token data.

;; ============================================================
;; SIP-009 NFT Trait Definition
;; ============================================================
(define-trait sip009-nft-trait
  (
    (get-last-token-id () (response uint uint))
    (get-token-uri (uint) (response (optional (string-ascii 256)) uint))
    (get-owner (uint) (response (optional principal) uint))
    (transfer (uint principal principal) (response bool uint))
  )
)

;; ============================================================
;; Constants
;; ============================================================
(define-constant CONTRACT-OWNER tx-sender)

(define-constant ERR-NOT-AUTHORIZED      (err u100))
(define-constant ERR-ALREADY-REGISTERED  (err u101))
(define-constant ERR-NOT-FOUND           (err u102))
(define-constant ERR-INVALID-INPUT       (err u103))
(define-constant ERR-COLLECTION-PAUSED   (err u104))

;; ============================================================
;; Data Storage
;; ============================================================

(define-data-var total-collections uint u0)

(define-map collections
  { collection-id: uint }
  {
    contract-address: principal,
    name: (string-ascii 64),
    description: (string-ascii 256),
    creator: principal,
    registered-at: uint,
    is-active: bool,
    total-supply: uint,
    cover-image-uri: (optional (string-ascii 256))
  }
)

(define-map contract-to-id
  { contract-address: principal }
  { collection-id: uint }
)

(define-map token-owner-cache
  { collection-id: uint, token-id: uint }
  { owner: principal, cached-at: uint }
)

;; ============================================================
;; Private Helpers
;; ============================================================

(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (collection-exists (collection-id uint))
  (is-some (map-get? collections { collection-id: collection-id }))
)

;; ============================================================
;; Public Functions
;; ============================================================

(define-public (register-collection
    (contract-address principal)
    (name (string-ascii 64))
    (description (string-ascii 256))
    (total-supply uint)
    (cover-image-uri (optional (string-ascii 256))))
  (let
    (
      (new-id (+ (var-get total-collections) u1))
    )
    (asserts! (is-none (map-get? contract-to-id { contract-address: contract-address }))
              ERR-ALREADY-REGISTERED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> total-supply u0) ERR-INVALID-INPUT)

    (map-set collections
      { collection-id: new-id }
      {
        contract-address: contract-address,
        name: name,
        description: description,
        creator: tx-sender,
        registered-at: block-height,
        is-active: true,
        total-supply: total-supply,
        cover-image-uri: cover-image-uri
      }
    )

    (map-set contract-to-id
      { contract-address: contract-address }
      { collection-id: new-id }
    )

    (var-set total-collections new-id)
    (ok new-id)
  )
)

(define-public (cache-token-owner
    (collection-id uint)
    (token-id uint)
    (owner principal))
  (begin
    (asserts! (collection-exists collection-id) ERR-NOT-FOUND)
    (map-set token-owner-cache
      { collection-id: collection-id, token-id: token-id }
      { owner: owner, cached-at: block-height }
    )
    (ok true)
  )
)

(define-public (deactivate-collection (collection-id uint))
  (let
    (
      (col (unwrap! (map-get? collections { collection-id: collection-id }) ERR-NOT-FOUND))
    )
    (asserts!
      (or (is-eq tx-sender (get creator col)) (is-contract-owner))
      ERR-NOT-AUTHORIZED
    )
    (map-set collections
      { collection-id: collection-id }
      (merge col { is-active: false })
    )
    (ok true)
  )
)

(define-public (reactivate-collection (collection-id uint))
  (let
    (
      (col (unwrap! (map-get? collections { collection-id: collection-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (map-set collections
      { collection-id: collection-id }
      (merge col { is-active: true })
    )
    (ok true)
  )
)

;; ============================================================
;; Read-Only Functions
;; ============================================================

(define-read-only (get-total-collections)
  (ok (var-get total-collections))
)

(define-read-only (get-collection (collection-id uint))
  (match (map-get? collections { collection-id: collection-id })
    col (ok col)
    ERR-NOT-FOUND
  )
)

(define-read-only (get-collection-id-by-address (contract-address principal))
  (match (map-get? contract-to-id { contract-address: contract-address })
    result (ok (get collection-id result))
    ERR-NOT-FOUND
  )
)

(define-read-only (get-collection-by-address (contract-address principal))
  (match (map-get? contract-to-id { contract-address: contract-address })
    result (get-collection (get collection-id result))
    ERR-NOT-FOUND
  )
)

(define-read-only (get-cached-token-owner (collection-id uint) (token-id uint))
  (match (map-get? token-owner-cache { collection-id: collection-id, token-id: token-id })
    cache (ok cache)
    ERR-NOT-FOUND
  )
)

(define-read-only (is-collection-creator (collection-id uint) (address principal))
  (match (map-get? collections { collection-id: collection-id })
    col (ok (is-eq (get creator col) address))
    ERR-NOT-FOUND
  )
)

(define-read-only (is-registered (contract-address principal))
  (ok (is-some (map-get? contract-to-id { contract-address: contract-address })))
)