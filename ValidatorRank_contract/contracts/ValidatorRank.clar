
;; title: ValidatorRank
;; version: 1.0.0
;; summary: Address reputation system for validator performance and reliability scoring
;; description: A smart contract that tracks and manages validator reputation scores based on performance metrics

;; Error constants
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-VALIDATOR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-SCORE (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-INVALID-PARAMETERS (err u104))

;; Contract constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-SCORE u100)
(define-constant MIN-SCORE u0)
(define-constant INITIAL-SCORE u50)

;; Data variables
(define-data-var total-validators uint u0)

;; Data maps
;; Main validator information
(define-map validators
  { validator: principal }
  {
    reputation-score: uint,
    total-votes: uint,
    positive-votes: uint,
    registration-block: uint,
    is-active: bool
  }
)

;; Validator performance metrics
(define-map performance-metrics
  { validator: principal }
  {
    uptime-percentage: uint,
    slash-count: uint,
    blocks-produced: uint,
    last-activity-block: uint
  }
)

;; Track who has voted for which validator (to prevent duplicate votes)
(define-map voter-records
  { voter: principal, validator: principal }
  { has-voted: bool, vote-type: (string-ascii 10) }
)

;; Authorized reporters (addresses that can update performance metrics)
(define-map authorized-reporters
  { reporter: principal }
  { is-authorized: bool }
)

;; Public functions

;; Register a new validator
(define-public (register-validator (validator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (is-none (map-get? validators { validator: validator })) ERR-ALREADY-EXISTS)

    (map-set validators
      { validator: validator }
      {
        reputation-score: INITIAL-SCORE,
        total-votes: u0,
        positive-votes: u0,
        registration-block: block-height,
        is-active: true
      }
    )

    (map-set performance-metrics
      { validator: validator }
      {
        uptime-percentage: u100,
        slash-count: u0,
        blocks-produced: u0,
        last-activity-block: block-height
      }
    )

    (var-set total-validators (+ (var-get total-validators) u1))
    (ok true)
  )
)

;; Vote for a validator (positive or negative)
(define-public (vote-for-validator (validator principal) (is-positive bool))
  (let
    (
      (current-validator (unwrap! (map-get? validators { validator: validator }) ERR-VALIDATOR-NOT-FOUND))
      (voter-record (map-get? voter-records { voter: tx-sender, validator: validator }))
    )

    ;; Check if validator exists and is active
    (asserts! (get is-active current-validator) ERR-VALIDATOR-NOT-FOUND)

    ;; Check if voter has already voted
    (asserts! (is-none voter-record) ERR-ALREADY-EXISTS)

    ;; Record the vote
    (map-set voter-records
      { voter: tx-sender, validator: validator }
      {
        has-voted: true,
        vote-type: (if is-positive "positive" "negative")
      }
    )

    ;; Update validator scores
    (map-set validators
      { validator: validator }
      {
        reputation-score: (calculate-new-score
                          (get reputation-score current-validator)
                          (get total-votes current-validator)
                          is-positive),
        total-votes: (+ (get total-votes current-validator) u1),
        positive-votes: (if is-positive
                          (+ (get positive-votes current-validator) u1)
                          (get positive-votes current-validator)),
        registration-block: (get registration-block current-validator),
        is-active: (get is-active current-validator)
      }
    )

    (ok true)
  )
)

;; Update performance metrics (only authorized reporters)
(define-public (update-performance-metrics
               (validator principal)
               (uptime uint)
               (slash-count uint)
               (blocks-produced uint))
  (begin
    ;; Check if reporter is authorized
    (asserts! (default-to false (get is-authorized (map-get? authorized-reporters { reporter: tx-sender }))) ERR-UNAUTHORIZED)

    ;; Check if validator exists
    (asserts! (is-some (map-get? validators { validator: validator })) ERR-VALIDATOR-NOT-FOUND)

    ;; Validate parameters
    (asserts! (<= uptime u100) ERR-INVALID-PARAMETERS)

    (map-set performance-metrics
      { validator: validator }
      {
        uptime-percentage: uptime,
        slash-count: slash-count,
        blocks-produced: blocks-produced,
        last-activity-block: block-height
      }
    )

    (ok true)
  )
)

;; Authorize a reporter
(define-public (authorize-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (map-set authorized-reporters
      { reporter: reporter }
      { is-authorized: true }
    )
    (ok true)
  )
)

;; Revoke reporter authorization
(define-public (revoke-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (map-set authorized-reporters
      { reporter: reporter }
      { is-authorized: false }
    )
    (ok true)
  )
)

;; Deactivate a validator
(define-public (deactivate-validator (validator principal))
  (let
    (
      (current-validator (unwrap! (map-get? validators { validator: validator }) ERR-VALIDATOR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)

    (map-set validators
      { validator: validator }
      {
        reputation-score: (get reputation-score current-validator),
        total-votes: (get total-votes current-validator),
        positive-votes: (get positive-votes current-validator),
        registration-block: (get registration-block current-validator),
        is-active: false
      }
    )
    (ok true)
  )
)

;; Read-only functions

;; Get validator information
(define-read-only (get-validator-info (validator principal))
  (map-get? validators { validator: validator })
)

;; Get validator performance metrics
(define-read-only (get-performance-metrics (validator principal))
  (map-get? performance-metrics { validator: validator })
)

;; Get validator reputation score
(define-read-only (get-reputation-score (validator principal))
  (match (map-get? validators { validator: validator })
    validator-info (ok (get reputation-score validator-info))
    ERR-VALIDATOR-NOT-FOUND
  )
)

;; Check if an address has voted for a specific validator
(define-read-only (has-voted (voter principal) (validator principal))
  (is-some (map-get? voter-records { voter: voter, validator: validator }))
)

;; Get total number of validators
(define-read-only (get-total-validators)
  (ok (var-get total-validators))
)

;; Check if reporter is authorized
(define-read-only (is-authorized-reporter (reporter principal))
  (default-to false (get is-authorized (map-get? authorized-reporters { reporter: reporter })))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  CONTRACT-OWNER
)

;; Private functions

;; Calculate new reputation score based on votes
(define-private (calculate-new-score (current-score uint) (total-votes uint) (is-positive bool))
  (let
    (
      (weight (if (> total-votes u10) u1 u2)) ;; Higher weight for early votes
      (score-change (if is-positive weight (- u0 weight)))
      (new-score (+ current-score score-change))
    )
    (if (> new-score MAX-SCORE)
      MAX-SCORE
      (if (< new-score MIN-SCORE)
        MIN-SCORE
        new-score
      )
    )
  )
)
