;; title: film-screenplay
;; version: 1.0.0
;; summary: IP registry smart contract for movie screenplay ownership and adaptation rights management
;; description: This contract allows creators to register screenplays, transfer ownership, grant adaptation rights, and manage royalties

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-rights (err u104))
(define-constant err-rights-expired (err u105))
(define-constant err-already-granted (err u106))

;; data vars
(define-data-var screenplay-id-nonce uint u0)

;; data maps

;; Screenplay registry: stores screenplay information
(define-map screenplays
    { screenplay-id: uint }
    {
        title: (string-ascii 100),
        owner: principal,
        registered-at: uint,
        ipfs-hash: (string-ascii 64),
        metadata-uri: (optional (string-ascii 256))
    }
)

;; Adaptation rights: tracks who has rights to adapt a screenplay
(define-map adaptation-rights
    { screenplay-id: uint, grantee: principal }
    {
        granted-at: uint,
        expires-at: (optional uint),
        royalty-percentage: uint,
        is-exclusive: bool,
        is-revoked: bool
    }
)

;; Screenplay ownership history
(define-map ownership-history
    { screenplay-id: uint, transfer-id: uint }
    {
        from: principal,
        to: principal,
        transferred-at: uint
    }
)

;; Track transfer count per screenplay
(define-map transfer-count
    { screenplay-id: uint }
    { count: uint }
)

;; public functions

;; Register a new screenplay
(define-public (register-screenplay (title (string-ascii 100)) (ipfs-hash (string-ascii 64)) (metadata-uri (optional (string-ascii 256))))
    (let
        (
            (new-id (+ (var-get screenplay-id-nonce) u1))
        )
        ;; Store screenplay data
        (map-set screenplays
            { screenplay-id: new-id }
            {
                title: title,
                owner: tx-sender,
                registered-at: block-height,
                ipfs-hash: ipfs-hash,
                metadata-uri: metadata-uri
            }
        )
        ;; Initialize transfer count
        (map-set transfer-count
            { screenplay-id: new-id }
            { count: u0 }
        )
        ;; Update nonce
        (var-set screenplay-id-nonce new-id)
        (ok new-id)
    )
)

;; Transfer screenplay ownership
(define-public (transfer-ownership (screenplay-id uint) (new-owner principal))
    (let
        (
            (screenplay (unwrap! (map-get? screenplays { screenplay-id: screenplay-id }) err-not-found))
            (current-transfer-count (default-to { count: u0 } (map-get? transfer-count { screenplay-id: screenplay-id })))
            (new-transfer-id (+ (get count current-transfer-count) u1))
        )
        ;; Verify caller is current owner
        (asserts! (is-eq tx-sender (get owner screenplay)) err-unauthorized)

        ;; Update screenplay owner
        (map-set screenplays
            { screenplay-id: screenplay-id }
            (merge screenplay { owner: new-owner })
        )

        ;; Record transfer history
        (map-set ownership-history
            { screenplay-id: screenplay-id, transfer-id: new-transfer-id }
            {
                from: tx-sender,
                to: new-owner,
                transferred-at: block-height
            }
        )

        ;; Update transfer count
        (map-set transfer-count
            { screenplay-id: screenplay-id }
            { count: new-transfer-id }
        )

        (ok true)
    )
)

;; Grant adaptation rights to another party
(define-public (grant-adaptation-rights
    (screenplay-id uint)
    (grantee principal)
    (expires-at (optional uint))
    (royalty-percentage uint)
    (is-exclusive bool))
    (let
        (
            (screenplay (unwrap! (map-get? screenplays { screenplay-id: screenplay-id }) err-not-found))
            (existing-rights (map-get? adaptation-rights { screenplay-id: screenplay-id, grantee: grantee }))
        )
        ;; Verify caller is owner
        (asserts! (is-eq tx-sender (get owner screenplay)) err-unauthorized)

        ;; Verify royalty percentage is valid (0-100)
        (asserts! (<= royalty-percentage u100) err-invalid-rights)

        ;; Check if rights already exist and are not revoked
        (asserts!
            (or
                (is-none existing-rights)
                (get is-revoked (unwrap-panic existing-rights))
            )
            err-already-granted
        )

        ;; Grant rights
        (map-set adaptation-rights
            { screenplay-id: screenplay-id, grantee: grantee }
            {
                granted-at: block-height,
                expires-at: expires-at,
                royalty-percentage: royalty-percentage,
                is-exclusive: is-exclusive,
                is-revoked: false
            }
        )

        (ok true)
    )
)

;; Revoke adaptation rights
(define-public (revoke-adaptation-rights (screenplay-id uint) (grantee principal))
    (let
        (
            (screenplay (unwrap! (map-get? screenplays { screenplay-id: screenplay-id }) err-not-found))
            (rights (unwrap! (map-get? adaptation-rights { screenplay-id: screenplay-id, grantee: grantee }) err-not-found))
        )
        ;; Verify caller is owner
        (asserts! (is-eq tx-sender (get owner screenplay)) err-unauthorized)

        ;; Revoke rights
        (map-set adaptation-rights
            { screenplay-id: screenplay-id, grantee: grantee }
            (merge rights { is-revoked: true })
        )

        (ok true)
    )
)

;; Update screenplay metadata
(define-public (update-metadata (screenplay-id uint) (new-metadata-uri (string-ascii 256)))
    (let
        (
            (screenplay (unwrap! (map-get? screenplays { screenplay-id: screenplay-id }) err-not-found))
        )
        ;; Verify caller is owner
        (asserts! (is-eq tx-sender (get owner screenplay)) err-unauthorized)

        ;; Update metadata
        (map-set screenplays
            { screenplay-id: screenplay-id }
            (merge screenplay { metadata-uri: (some new-metadata-uri) })
        )

        (ok true)
    )
)

;; read only functions

;; Get screenplay details
(define-read-only (get-screenplay (screenplay-id uint))
    (ok (map-get? screenplays { screenplay-id: screenplay-id }))
)

;; Get screenplay owner
(define-read-only (get-screenplay-owner (screenplay-id uint))
    (ok (get owner (unwrap! (map-get? screenplays { screenplay-id: screenplay-id }) err-not-found)))
)

;; Get adaptation rights for a specific grantee
(define-read-only (get-adaptation-rights (screenplay-id uint) (grantee principal))
    (ok (map-get? adaptation-rights { screenplay-id: screenplay-id, grantee: grantee }))
)

;; Check if adaptation rights are valid (not revoked and not expired)
(define-read-only (is-rights-valid (screenplay-id uint) (grantee principal))
    (let
        (
            (rights (unwrap! (map-get? adaptation-rights { screenplay-id: screenplay-id, grantee: grantee }) err-not-found))
        )
        (ok (and
            (not (get is-revoked rights))
            (match (get expires-at rights)
                expiry (> expiry block-height)
                true
            )
        ))
    )
)

;; Get ownership transfer history
(define-read-only (get-transfer-history (screenplay-id uint) (transfer-id uint))
    (ok (map-get? ownership-history { screenplay-id: screenplay-id, transfer-id: transfer-id }))
)

;; Get total number of transfers for a screenplay
(define-read-only (get-transfer-count (screenplay-id uint))
    (ok (default-to { count: u0 } (map-get? transfer-count { screenplay-id: screenplay-id })))
)

;; Get current screenplay ID nonce
(define-read-only (get-screenplay-nonce)
    (ok (var-get screenplay-id-nonce))
)

;; Check if caller is screenplay owner
(define-read-only (is-screenplay-owner (screenplay-id uint) (caller principal))
    (let
        (
            (screenplay (unwrap! (map-get? screenplays { screenplay-id: screenplay-id }) err-not-found))
        )
        (ok (is-eq caller (get owner screenplay)))
    )
)
