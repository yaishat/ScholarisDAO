;; Scholaris DAO
;; A decentralized autonomous organization where scholars collectively fund research projects through peer review
;; Built on Stacks blockchain for transparent and democratic research funding

;; Token definitions  
(define-fungible-token scholaris-token)

;; Constants - Error codes
(define-constant err-not-scholar (err u301))
(define-constant err-experiment-not-found (err u302))
(define-constant err-review-period-closed (err u303))
(define-constant err-insufficient-funding (err u304))
(define-constant err-duplicate-review (err u305))
(define-constant err-review-ongoing (err u306))
(define-constant err-experiment-concluded (err u307))
(define-constant err-rejected-proposal (err u308))

;; Data variables
(define-data-var experiment-sequence uint u0)

;; Data maps
(define-map scholars principal bool)
(define-map experiments
  uint
  {
    principal-investigator: principal,
    funding-request: uint,
    grantee: principal,
    approval-count: uint,
    rejection-count: uint,
    review-deadline: uint,
    funded: bool
  }
)
(define-map peer-reviews { experiment-id: uint, reviewer: principal } bool)

;; Public functions

;; Join the Scholaris DAO as a scholar
(define-public (join-scholaris-dao)
  (begin
    (map-set scholars tx-sender true)
    (ok true)
  )
)

;; Add funding to the DAO treasury (mints tokens to sender)
(define-public (add-funding (amount uint))
  (begin
    (asserts! (is-scholar tx-sender) err-not-scholar)
    (ft-mint? scholaris-token amount tx-sender)
  )
)

;; Submit a research proposal for peer review and funding
(define-public (submit-proposal (funding-request uint) (grantee principal))
  (let ((experiment-id (+ (var-get experiment-sequence) u1)))
    (asserts! (is-scholar tx-sender) err-not-scholar)
    (map-set experiments experiment-id {
      principal-investigator: tx-sender,
      funding-request: funding-request,
      grantee: grantee,
      approval-count: u0,
      rejection-count: u0,
      review-deadline: (+ stacks-block-height u144), ;; ~24 hours on Stacks
      funded: false
    })
    (var-set experiment-sequence experiment-id)
    (ok experiment-id)
  )
)

;; Submit a peer review for a research proposal
(define-public (submit-review (experiment-id uint) (approve bool))
  (let ((experiment (unwrap! (map-get? experiments experiment-id) err-experiment-not-found)))
    (asserts! (is-scholar tx-sender) err-not-scholar)
    (asserts! (< stacks-block-height (get review-deadline experiment)) err-review-period-closed)
    (asserts! (is-none (map-get? peer-reviews { experiment-id: experiment-id, reviewer: tx-sender })) err-duplicate-review)
    
    (map-set peer-reviews { experiment-id: experiment-id, reviewer: tx-sender } true)
    
    (if approve
      (map-set experiments experiment-id (merge experiment { approval-count: (+ (get approval-count experiment) u1) }))
      (map-set experiments experiment-id (merge experiment { rejection-count: (+ (get rejection-count experiment) u1) }))
    )
    (ok true)
  )
)

;; Distribute funding to approved research proposals
(define-public (distribute-funding (experiment-id uint))
  (let ((experiment (unwrap! (map-get? experiments experiment-id) err-experiment-not-found)))
    (asserts! (>= stacks-block-height (get review-deadline experiment)) err-review-ongoing)
    (asserts! (not (get funded experiment)) err-experiment-concluded)
    (asserts! (> (get approval-count experiment) (get rejection-count experiment)) err-rejected-proposal)
    (asserts! (>= (ft-get-balance scholaris-token (as-contract tx-sender)) (get funding-request experiment)) err-insufficient-funding)
    
    (try! (as-contract (ft-transfer? scholaris-token (get funding-request experiment) tx-sender (get grantee experiment))))
    (map-set experiments experiment-id (merge experiment { funded: true }))
    (ok true)
  )
)

;; Read-only functions

;; Check if an address is registered as a scholar
(define-read-only (is-scholar (scientist principal))
  (default-to false (map-get? scholars scientist))
)

;; Get current DAO treasury balance
(define-read-only (get-dao-treasury)
  (ft-get-balance scholaris-token (as-contract tx-sender))
)

;; Get information about a specific research proposal
(define-read-only (get-experiment-info (experiment-id uint))
  (map-get? experiments experiment-id)
)

;; Get scholar's token balance
(define-read-only (get-scholar-balance (scholar principal))
  (ft-get-balance scholaris-token scholar)
)

;; Get current experiment sequence number
(define-read-only (get-current-experiment-id)
  (var-get experiment-sequence)
)