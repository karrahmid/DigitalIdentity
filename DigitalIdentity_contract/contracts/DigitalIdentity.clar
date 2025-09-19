
;; title: DigitalIdentity
;; version: 1.0.0
;; summary: A digital identity management system with privacy features
;; description: This contract provides synthetic assets for digital ID and privacy technology exposure,
;;              allowing users to create, manage, and verify digital identities while maintaining privacy controls.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-IDENTITY-EXISTS (err u101))
(define-constant ERR-IDENTITY-NOT-FOUND (err u102))
(define-constant ERR-INVALID-SIGNATURE (err u103))
(define-constant ERR-PRIVACY-LEVEL-INVALID (err u104))
(define-constant ERR-ACCESS-DENIED (err u105))

(define-constant CONTRACT-OWNER tx-sender)

;; data vars
;;
(define-data-var identity-nonce uint u0)
(define-data-var contract-active bool true)

;; data maps
;;
;; Main identity registry
(define-map identities
  { identity-id: uint }
  {
    owner: principal,
    public-key: (buff 33),
    privacy-level: uint, ;; 0=public, 1=semi-private, 2=fully-private
    metadata-hash: (buff 32),
    created-at: uint,
    updated-at: uint,
    active: bool
  }
)

;; Identity verification status
(define-map identity-verifications
  { identity-id: uint, verifier: principal }
  {
    verified: bool,
    verification-level: uint, ;; 1=basic, 2=enhanced, 3=premium
    verified-at: uint,
    expires-at: (optional uint)
  }
)

;; Privacy settings for identity access
(define-map privacy-permissions
  { identity-id: uint, accessor: principal }
  {
    access-level: uint, ;; 1=basic-info, 2=extended-info, 3=full-access
    granted-at: uint,
    expires-at: (optional uint)
  }
)

;; Mapping from principal to their identity ID
(define-map principal-to-identity
  { owner: principal }
  { identity-id: uint }
)

;; public functions
;;

;; Create a new digital identity
(define-public (create-identity (public-key (buff 33)) (privacy-level uint) (metadata-hash (buff 32)))
  (let
    (
      (new-id (+ (var-get identity-nonce) u1))
      (caller tx-sender)
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? principal-to-identity { owner: caller })) ERR-IDENTITY-EXISTS)
    (asserts! (<= privacy-level u2) ERR-PRIVACY-LEVEL-INVALID)

    ;; Create the identity
    (map-set identities
      { identity-id: new-id }
      {
        owner: caller,
        public-key: public-key,
        privacy-level: privacy-level,
        metadata-hash: metadata-hash,
        created-at: block-height,
        updated-at: block-height,
        active: true
      }
    )

    ;; Map principal to identity ID
    (map-set principal-to-identity
      { owner: caller }
      { identity-id: new-id }
    )

    ;; Update nonce
    (var-set identity-nonce new-id)

    (ok new-id)
  )
)

;; Update identity metadata
(define-public (update-identity (identity-id uint) (metadata-hash (buff 32)))
  (let
    (
      (identity (unwrap! (map-get? identities { identity-id: identity-id }) ERR-IDENTITY-NOT-FOUND))
      (caller tx-sender)
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get owner identity) caller) ERR-NOT-AUTHORIZED)
    (asserts! (get active identity) ERR-IDENTITY-NOT-FOUND)

    (map-set identities
      { identity-id: identity-id }
      (merge identity {
        metadata-hash: metadata-hash,
        updated-at: block-height
      })
    )

    (ok true)
  )
)

;; Update privacy level
(define-public (update-privacy-level (identity-id uint) (new-privacy-level uint))
  (let
    (
      (identity (unwrap! (map-get? identities { identity-id: identity-id }) ERR-IDENTITY-NOT-FOUND))
      (caller tx-sender)
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get owner identity) caller) ERR-NOT-AUTHORIZED)
    (asserts! (get active identity) ERR-IDENTITY-NOT-FOUND)
    (asserts! (<= new-privacy-level u2) ERR-PRIVACY-LEVEL-INVALID)

    (map-set identities
      { identity-id: identity-id }
      (merge identity {
        privacy-level: new-privacy-level,
        updated-at: block-height
      })
    )

    (ok true)
  )
)

;; Grant access permission to another principal
(define-public (grant-access (identity-id uint) (accessor principal) (access-level uint) (duration (optional uint)))
  (let
    (
      (identity (unwrap! (map-get? identities { identity-id: identity-id }) ERR-IDENTITY-NOT-FOUND))
      (caller tx-sender)
      (expires-at (match duration
        some-duration (some (+ block-height some-duration))
        none))
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get owner identity) caller) ERR-NOT-AUTHORIZED)
    (asserts! (get active identity) ERR-IDENTITY-NOT-FOUND)
    (asserts! (<= access-level u3) ERR-PRIVACY-LEVEL-INVALID)

    (map-set privacy-permissions
      { identity-id: identity-id, accessor: accessor }
      {
        access-level: access-level,
        granted-at: block-height,
        expires-at: expires-at
      }
    )

    (ok true)
  )
)

;; Revoke access permission
(define-public (revoke-access (identity-id uint) (accessor principal))
  (let
    (
      (identity (unwrap! (map-get? identities { identity-id: identity-id }) ERR-IDENTITY-NOT-FOUND))
      (caller tx-sender)
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get owner identity) caller) ERR-NOT-AUTHORIZED)
    (asserts! (get active identity) ERR-IDENTITY-NOT-FOUND)

    (map-delete privacy-permissions { identity-id: identity-id, accessor: accessor })

    (ok true)
  )
)

;; Verify an identity (only for authorized verifiers)
(define-public (verify-identity (identity-id uint) (verification-level uint) (duration (optional uint)))
  (let
    (
      (identity (unwrap! (map-get? identities { identity-id: identity-id }) ERR-IDENTITY-NOT-FOUND))
      (caller tx-sender)
      (expires-at (match duration
        some-duration (some (+ block-height some-duration))
        none))
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (get active identity) ERR-IDENTITY-NOT-FOUND)
    (asserts! (<= verification-level u3) ERR-PRIVACY-LEVEL-INVALID)

    ;; In a real implementation, you'd check if caller is an authorized verifier
    ;; For now, anyone can verify (this could be enhanced with a verifier registry)

    (map-set identity-verifications
      { identity-id: identity-id, verifier: caller }
      {
        verified: true,
        verification-level: verification-level,
        verified-at: block-height,
        expires-at: expires-at
      }
    )

    (ok true)
  )
)

;; Deactivate an identity
(define-public (deactivate-identity (identity-id uint))
  (let
    (
      (identity (unwrap! (map-get? identities { identity-id: identity-id }) ERR-IDENTITY-NOT-FOUND))
      (caller tx-sender)
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get owner identity) caller) ERR-NOT-AUTHORIZED)

    (map-set identities
      { identity-id: identity-id }
      (merge identity {
        active: false,
        updated-at: block-height
      })
    )

    (ok true)
  )
)

;; read only functions
;;

;; Get identity information (respects privacy settings)
(define-read-only (get-identity (identity-id uint))
  (let
    (
      (identity (unwrap! (map-get? identities { identity-id: identity-id }) ERR-IDENTITY-NOT-FOUND))
      (caller tx-sender)
      (privacy-level (get privacy-level identity))
    )

    ;; Check if caller has access based on privacy level
    (if (or
          (is-eq (get owner identity) caller) ;; Owner can always see their identity
          (is-eq privacy-level u0) ;; Public identities are visible to all
          (and
            (>= privacy-level u1)
            (is-some (map-get? privacy-permissions { identity-id: identity-id, accessor: caller }))
          )
        )
      (ok identity)
      ERR-ACCESS-DENIED
    )
  )
)

;; Get identity by principal
(define-read-only (get-identity-by-principal (owner principal))
  (match (map-get? principal-to-identity { owner: owner })
    some-mapping (get-identity (get identity-id some-mapping))
    ERR-IDENTITY-NOT-FOUND
  )
)

;; Check verification status
(define-read-only (get-verification (identity-id uint) (verifier principal))
  (map-get? identity-verifications { identity-id: identity-id, verifier: verifier })
)

;; Check access permissions
(define-read-only (get-access-permission (identity-id uint) (accessor principal))
  (map-get? privacy-permissions { identity-id: identity-id, accessor: accessor })
)

;; Get current identity nonce
(define-read-only (get-identity-nonce)
  (var-get identity-nonce)
)

;; Check if contract is active
(define-read-only (is-contract-active)
  (var-get contract-active)
)

;; Verify if an identity exists and is active
(define-read-only (identity-exists (identity-id uint))
  (match (map-get? identities { identity-id: identity-id })
    some-identity (get active some-identity)
    false
  )
)

;; private functions
;;

;; Helper function to check if access permission is valid and not expired
(define-private (is-access-valid (permission (optional { access-level: uint, granted-at: uint, expires-at: (optional uint) })))
  (match permission
    some-perm (match (get expires-at some-perm)
      some-expiry (< block-height some-expiry)
      true
    )
    false
  )
)

;; Admin function to toggle contract active status (only contract owner)
(define-public (set-contract-active (active bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-active active)
    (ok active)
  )
)
