;; SkillX Badges - Professional Skill Certification NFTs
;; A comprehensive NFT system for blockchain-based professional certifications

;; Define the NFT trait for SIP-009 compliance
(define-non-fungible-token skillx-badge uint)

;; Constants for error handling
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-BADGE-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-AUTHORIZED (err u102))
(define-constant ERR-NOT-ISSUER (err u103))
(define-constant ERR-INVALID-RECIPIENT (err u104))
(define-constant ERR-BADGE-EXPIRED (err u105))
(define-constant ERR-EMPTY-SKILL-NAME (err u106))
(define-constant ERR-EMPTY-DESCRIPTION (err u107))
(define-constant ERR-INVALID-TIMESTAMP (err u108))
(define-constant ERR-OWNER-ONLY (err u109))
(define-constant ERR-SELF-TRANSFER (err u110))

;; Contract deployer is the initial admin
(define-constant CONTRACT-OWNER tx-sender)

;; Data variables for tracking system state
(define-data-var badge-counter uint u0)
(define-data-var total-issuers uint u0)

;; Badge metadata structure
(define-map badge-metadata
  uint
  {
    skill-name: (string-ascii 100),
    description: (string-ascii 500),
    issue-date: uint,
    expiration-date: (optional uint),
    issuer: principal,
    is-active: bool
  }
)

;; Authorized badge issuers
(define-map authorized-issuers principal bool)

;; User badge counts for analytics
(define-map user-badge-count principal uint)

;; Issuer statistics
(define-map issuer-stats
  principal
  {
    total-issued: uint,
    active-badges: uint
  }
)

;; Badge categories for organization
(define-map badge-categories
  uint
  (string-ascii 50)
)

;; Initialize contract owner as first authorized issuer
(map-set authorized-issuers CONTRACT-OWNER true)
(var-set total-issuers u1)

;; Private function to increment badge counter
(define-private (increment-badge-counter)
  (let ((current-count (var-get badge-counter)))
    (var-set badge-counter (+ current-count u1))
    (+ current-count u1)
  )
)

;; Private function to update user badge count
(define-private (update-user-badge-count (user principal) (increment bool))
  (let ((current-count (default-to u0 (map-get? user-badge-count user))))
    (if increment
      (map-set user-badge-count user (+ current-count u1))
      (if (> current-count u0)
        (map-set user-badge-count user (- current-count u1))
        false
      )
    )
  )
)

;; Private function to update issuer statistics
(define-private (update-issuer-stats (issuer principal) (increment-total bool) (increment-active bool))
  (let ((current-stats (default-to {total-issued: u0, active-badges: u0} (map-get? issuer-stats issuer))))
    (map-set issuer-stats
      issuer
      {
        total-issued: (if increment-total (+ (get total-issued current-stats) u1) (get total-issued current-stats)),
        active-badges: (if increment-active 
                        (+ (get active-badges current-stats) u1) 
                        (if (> (get active-badges current-stats) u0)
                          (- (get active-badges current-stats) u1)
                          (get active-badges current-stats)
                        )
                      )
      }
    )
  )
)

;; Private function to validate skill name and description
(define-private (validate-badge-data (skill-name (string-ascii 100)) (description (string-ascii 500)))
  (and
    (> (len skill-name) u0)
    (> (len description) u0)
    (<= (len skill-name) u100)
    (<= (len description) u500)
  )
)

;; Private function to check if badge is expired
(define-private (is-badge-expired (badge-id uint))
  (match (map-get? badge-metadata badge-id)
    badge-info
    (match (get expiration-date badge-info)
      exp-date (>= stacks-block-height exp-date)
      false
    )
    true
  )
)

;; Public function: Add authorized issuer (admin only)
(define-public (add-authorized-issuer (new-issuer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (default-to false (map-get? authorized-issuers new-issuer))) ERR-ALREADY-AUTHORIZED)
    (map-set authorized-issuers new-issuer true)
    (var-set total-issuers (+ (var-get total-issuers) u1))
    (ok true)
  )
)

;; Public function: Remove authorized issuer (admin only)
(define-public (remove-authorized-issuer (issuer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq issuer CONTRACT-OWNER)) ERR-OWNER-ONLY)
    (asserts! (default-to false (map-get? authorized-issuers issuer)) ERR-NOT-ISSUER)
    (map-set authorized-issuers issuer false)
    (var-set total-issuers (- (var-get total-issuers) u1))
    (ok true)
  )
)

;; Public function: Mint a new skill badge
(define-public (mint-badge
  (skill-name (string-ascii 100))
  (description (string-ascii 500))
  (issue-date uint)
  (expiration-date (optional uint))
  (recipient principal)
  )
  (let ((badge-id (increment-badge-counter)))
    (begin
      ;; Validate inputs
      (asserts! (default-to false (map-get? authorized-issuers tx-sender)) ERR-NOT-AUTHORIZED)
      (asserts! (validate-badge-data skill-name description) ERR-EMPTY-SKILL-NAME)
      (asserts! (<= issue-date stacks-block-height) ERR-INVALID-TIMESTAMP)
      (asserts! (not (is-eq recipient 'SP000000000000000000002Q6VF78)) ERR-INVALID-RECIPIENT)
      
      ;; Validate expiration date if provided
      (match expiration-date
        exp-date (asserts! (> exp-date issue-date) ERR-INVALID-TIMESTAMP)
        true
      )
      
      ;; Mint the NFT
      (try! (nft-mint? skillx-badge badge-id recipient))
      
      ;; Store badge metadata
      (map-set badge-metadata
        badge-id
        {
          skill-name: skill-name,
          description: description,
          issue-date: issue-date,
          expiration-date: expiration-date,
          issuer: tx-sender,
          is-active: true
        }
      )
      
      ;; Update statistics
      (update-user-badge-count recipient true)
      (update-issuer-stats tx-sender true true)
      
      (ok badge-id)
    )
  )
)

;; Public function: Transfer badge ownership
(define-public (transfer (badge-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq sender recipient)) ERR-SELF-TRANSFER)
    (asserts! (not (is-eq recipient 'SP000000000000000000002Q6VF78)) ERR-INVALID-RECIPIENT)
    (asserts! (not (is-badge-expired badge-id)) ERR-BADGE-EXPIRED)
    
    ;; Transfer the NFT
    (try! (nft-transfer? skillx-badge badge-id sender recipient))
    
    ;; Update user badge counts
    (update-user-badge-count sender false)
    (update-user-badge-count recipient true)
    
    (ok true)
  )
)

;; Public function: Deactivate a badge (issuer only)
(define-public (deactivate-badge (badge-id uint))
  (match (map-get? badge-metadata badge-id)
    badge-info
    (begin
      (asserts! (is-eq tx-sender (get issuer badge-info)) ERR-NOT-AUTHORIZED)
      (asserts! (get is-active badge-info) ERR-BADGE-NOT-FOUND)
      
      (map-set badge-metadata
        badge-id
        (merge badge-info {is-active: false})
      )
      
      ;; Update issuer statistics
      (update-issuer-stats tx-sender false false)
      
      (ok true)
    )
    ERR-BADGE-NOT-FOUND
  )
)

;; Public function: Reactivate a badge (issuer only)
(define-public (reactivate-badge (badge-id uint))
  (match (map-get? badge-metadata badge-id)
    badge-info
    (begin
      (asserts! (is-eq tx-sender (get issuer badge-info)) ERR-NOT-AUTHORIZED)
      (asserts! (not (get is-active badge-info)) ERR-BADGE-NOT-FOUND)
      
      (map-set badge-metadata
        badge-id
        (merge badge-info {is-active: true})
      )
      
      ;; Update issuer statistics
      (update-issuer-stats tx-sender false true)
      
      (ok true)
    )
    ERR-BADGE-NOT-FOUND
  )
)

;; Public function: Set badge category (issuer only)
(define-public (set-badge-category (badge-id uint) (category (string-ascii 50)))
  (match (map-get? badge-metadata badge-id)
    badge-info
    (begin
      (asserts! (is-eq tx-sender (get issuer badge-info)) ERR-NOT-AUTHORIZED)
      (asserts! (> (len category) u0) ERR-EMPTY-SKILL-NAME)
      
      (map-set badge-categories badge-id category)
      (ok true)
    )
    ERR-BADGE-NOT-FOUND
  )
)

;; Read-only function: Get badge owner
(define-read-only (get-owner (badge-id uint))
  (ok (nft-get-owner? skillx-badge badge-id))
)

;; Read-only function: Get badge metadata
(define-read-only (get-badge-metadata (badge-id uint))
  (map-get? badge-metadata badge-id)
)

;; Read-only function: Check if address is authorized issuer
(define-read-only (is-authorized-issuer (address principal))
  (default-to false (map-get? authorized-issuers address))
)

;; Read-only function: Get total badges issued
(define-read-only (get-total-badges)
  (var-get badge-counter)
)

;; Read-only function: Get user badge count
(define-read-only (get-user-badge-count (user principal))
  (default-to u0 (map-get? user-badge-count user))
)

;; Read-only function: Get issuer statistics
(define-read-only (get-issuer-stats (issuer principal))
  (map-get? issuer-stats issuer)
)

;; Read-only function: Get total authorized issuers
(define-read-only (get-total-issuers)
  (var-get total-issuers)
)

;; Read-only function: Check if badge is expired
(define-read-only (is-expired (badge-id uint))
  (is-badge-expired badge-id)
)

;; Read-only function: Get badge category
(define-read-only (get-badge-category (badge-id uint))
  (map-get? badge-categories badge-id)
)

;; Read-only function: Validate badge authenticity
(define-read-only (validate-badge (badge-id uint))
  (match (map-get? badge-metadata badge-id)
    badge-info
    (let (
      (is-valid-issuer (default-to false (map-get? authorized-issuers (get issuer badge-info))))
      (is-not-expired (not (is-badge-expired badge-id)))
      (is-active (get is-active badge-info))
    )
      {
        is-valid: (and is-valid-issuer is-not-expired is-active),
        issuer-authorized: is-valid-issuer,
        not-expired: is-not-expired,
        active: is-active
      }
    )
    {is-valid: false, issuer-authorized: false, not-expired: false, active: false}
  )
)

;; Read-only function: Get contract information
(define-read-only (get-contract-info)
  {
    name: "SkillX Badges",
    version: "1.0.0",
    description: "Professional skill certification NFTs on Stacks blockchain",
    total-badges: (var-get badge-counter),
    total-issuers: (var-get total-issuers),
    contract-owner: CONTRACT-OWNER
  }
)

