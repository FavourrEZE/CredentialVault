;; CredentialVault - Digital Certification Management Smart Contract
;; A decentralized credential verification system secured by Bitcoin through Stacks

;; Constants
(define-constant contract-issuer tx-sender)
(define-constant err-issuer-only (err u100))
(define-constant err-credential-not-found (err u101))
(define-constant err-permission-denied (err u102))
(define-constant err-credential-exists (err u103))
(define-constant err-invalid-status (err u104))

;; Data Variables
(define-data-var credential-counter uint u0)

;; Credential Status Options
(define-constant STATUS-ISSUED u0)
(define-constant STATUS-VALIDATED u1)
(define-constant STATUS-SUSPENDED u2)
(define-constant STATUS-REVOKED u3)

;; Data Maps
(define-map credentials
    { credential-id: uint }
    {
        certificate-hash: (string-ascii 100),
        issuer: principal,
        current-holder: principal,
        status: uint,
        issued-at: uint,
        updated-at: uint,
        institution-name: (string-ascii 100),
        credential-type: (string-ascii 100)
    }
)

(define-map verification-log
    { credential-id: uint, log-id: uint }
    {
        verifier: principal,
        status: uint,
        entity: (string-ascii 100),
        timestamp: uint,
        remarks: (string-ascii 256)
    }
)

(define-map log-counter
    { credential-id: uint }
    { total-logs: uint }
)

(define-map trusted-verifiers
    { verifier: principal, issuer: principal }
    { trusted: bool }
)

;; Read-only functions
(define-read-only (get-credential (credential-id uint))
    (map-get? credentials { credential-id: credential-id })
)

(define-read-only (get-log (credential-id uint) (log-id uint))
    (map-get? verification-log { credential-id: credential-id, log-id: log-id })
)

(define-read-only (get-log-count (credential-id uint))
    (default-to { total-logs: u0 } (map-get? log-counter { credential-id: credential-id }))
)

(define-read-only (is-verifier-trusted (verifier principal) (issuer principal))
    (default-to false (get trusted (map-get? trusted-verifiers { verifier: verifier, issuer: issuer })))
)

;; Private functions
(define-private (record-log (credential-id uint))
    (let
        (
            (current-total (get total-logs (get-log-count credential-id)))
            (new-total (+ current-total u1))
        )
        (map-set log-counter
            { credential-id: credential-id }
            { total-logs: new-total }
        )
        new-total
    )
)

;; Public functions
(define-public (issue-credential (certificate-hash (string-ascii 100)) (institution-name (string-ascii 100)) (credential-type (string-ascii 100)))
    (let
        (
            (credential-id (var-get credential-counter))
            (current-height stacks-block-height)
        )
        ;; Create credential entry
        (map-set credentials
            { credential-id: credential-id }
            {
                certificate-hash: certificate-hash,
                issuer: tx-sender,
                current-holder: tx-sender,
                status: STATUS-ISSUED,
                issued-at: current-height,
                updated-at: current-height,
                institution-name: institution-name,
                credential-type: credential-type
            }
        )
        ;; Initialize log counter
        (map-set log-counter
            { credential-id: credential-id }
            { total-logs: u0 }
        )
        ;; Log initial entry
        (map-set verification-log
            { credential-id: credential-id, log-id: u0 }
            {
                verifier: tx-sender,
                status: STATUS-ISSUED,
                entity: institution-name,
                timestamp: current-height,
                remarks: "Credential issued and recorded on blockchain"
            }
        )
        ;; Increment log counter
        (record-log credential-id)
        ;; Increment credential counter
        (var-set credential-counter (+ credential-id u1))
        (ok credential-id)
    )
)

(define-public (update-credential-status (credential-id uint) (new-status uint) (entity (string-ascii 100)) (remarks (string-ascii 256)))
    (let
        (
            (credential-data (unwrap! (get-credential credential-id) err-credential-not-found))
            (next-log (get total-logs (get-log-count credential-id)))
            (current-height stacks-block-height)
        )
        ;; Check if caller is current holder or trusted verifier
        (asserts! (or 
            (is-eq tx-sender (get current-holder credential-data))
            (is-verifier-trusted tx-sender (get issuer credential-data))
        ) err-permission-denied)
        
        ;; Validate status
        (asserts! (<= new-status STATUS-REVOKED) err-invalid-status)
        
        ;; Update credential
        (map-set credentials
            { credential-id: credential-id }
            (merge credential-data {
                status: new-status,
                updated-at: current-height
            })
        )
        
        ;; Add verification log entry
        (map-set verification-log
            { credential-id: credential-id, log-id: next-log }
            {
                verifier: tx-sender,
                status: new-status,
                entity: entity,
                timestamp: current-height,
                remarks: remarks
            }
        )
        
        ;; Record log
        (record-log credential-id)
        (ok true)
    )
)

(define-public (transfer-credential (credential-id uint) (new-holder principal) (entity (string-ascii 100)) (remarks (string-ascii 256)))
    (let
        (
            (credential-data (unwrap! (get-credential credential-id) err-credential-not-found))
            (next-log (get total-logs (get-log-count credential-id)))
            (current-height stacks-block-height)
        )
        ;; Check if caller is current holder or trusted verifier
        (asserts! (or 
            (is-eq tx-sender (get current-holder credential-data))
            (is-verifier-trusted tx-sender (get issuer credential-data))
        ) err-permission-denied)
        
        ;; Update credential holder
        (map-set credentials
            { credential-id: credential-id }
            (merge credential-data {
                current-holder: new-holder,
                updated-at: current-height,
                status: STATUS-SUSPENDED
            })
        )
        
        ;; Add verification log entry
        (map-set verification-log
            { credential-id: credential-id, log-id: next-log }
            {
                verifier: new-holder,
                status: STATUS-SUSPENDED,
                entity: entity,
                timestamp: current-height,
                remarks: remarks
            }
        )
        
        ;; Record log
        (record-log credential-id)
        (ok true)
    )
)

(define-public (add-trusted-verifier (verifier principal))
    (begin
        (map-set trusted-verifiers
            { verifier: verifier, issuer: tx-sender }
            { trusted: true }
        )
        (ok true)
    )
)

(define-public (revoke-trusted-verifier (verifier principal))
    (begin
        (map-set trusted-verifiers
            { verifier: verifier, issuer: tx-sender }
            { trusted: false }
        )
        (ok true)
    )
)