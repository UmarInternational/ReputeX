;; ReputeX - Enhanced DAO Reputation System
;; A comprehensive reputation tracking system for DAOs on Stacks blockchain

(define-constant admin tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-participant-not-found (err u101))
(define-constant err-access-denied (err u102))
(define-constant err-invalid-reputation (err u103))
(define-constant err-invalid-parameter (err u104))
(define-constant err-invalid-proposal-id (err u111))
(define-constant err-invalid-activity (err u112))
(define-constant err-delegation-exists (err u113))
(define-constant err-milestone-not-reached (err u114))
(define-constant err-arithmetic-overflow (err u115))
(define-constant max-proposal-id u1000000)
(define-constant max-score u1000)
(define-constant min-milestone-level u1)
(define-constant max-milestone-level u10)

;; Enhanced Data Maps
(define-map reputation-delegation
    principal
    {
        delegate: principal,
        delegation-power: uint,
        active: bool,
        created-at: uint
    }
)

(define-map milestone-achievements
    {participant: principal, milestone-level: uint}
    {
        achieved-at: uint,
        bonus-awarded: uint,
        verified: bool
    }
)

(define-map participant-analytics 
    principal 
    {
        reputation-score: uint,
        proposals-launched: uint,
        votes-cast: uint,
        last-engagement: uint,
        assignments-completed: uint,
        successful-proposals: uint,
        vote-participation-rate: uint,
        community-endorsements: uint
    }
)

(define-map engagement-rewards
    {engagement-type: (string-ascii 24)}
    {
        base-score: uint,
        scaling-factor: uint,
        minimum-threshold: uint
    }
)

(define-map proposal-registry
    uint
    {
        originator: principal,
        state: (string-ascii 12),
        vote-count: uint,
        launched-at: uint
    }
)

;; Initialize engagement rewards with enhanced parameters
(map-set engagement-rewards 
    {engagement-type: "proposal"} 
    {
        base-score: u10,
        scaling-factor: u2,
        minimum-threshold: u5
    }
)
(map-set engagement-rewards 
    {engagement-type: "vote"} 
    {
        base-score: u5,
        scaling-factor: u1,
        minimum-threshold: u10
    }
)
(map-set engagement-rewards 
    {engagement-type: "assignment"} 
    {
        base-score: u15,
        scaling-factor: u3,
        minimum-threshold: u3
    }
)

;; Input Validation Functions
(define-private (is-valid-proposal-id (proposal-id uint))
    (and 
        (> proposal-id u0)
        (<= proposal-id max-proposal-id)
    )
)

(define-private (is-valid-score (score uint))
    (<= score max-score)
)

(define-private (is-valid-engagement (engagement-type (string-ascii 24)))
    (or 
        (is-eq engagement-type "proposal")
        (is-eq engagement-type "vote")
        (is-eq engagement-type "assignment")
    )
)

(define-private (is-valid-milestone-level (milestone-level uint))
    (and 
        (>= milestone-level min-milestone-level)
        (<= milestone-level max-milestone-level)
    )
)

(define-private (is-valid-principal (participant principal))
    (not (is-eq participant 'SP000000000000000000002Q6VF78))
)

;; Enhanced Public Functions

(define-public (register-participant)
    (begin
        (asserts! (is-none (get-participant-analytics tx-sender)) (err u105))
        (ok (map-set participant-analytics tx-sender {
            reputation-score: u0,
            proposals-launched: u0,
            votes-cast: u0,
            last-engagement: stacks-block-height,
            assignments-completed: u0,
            successful-proposals: u0,
            vote-participation-rate: u0,
            community-endorsements: u0
        }))
    )
)

(define-public (log-proposal (proposal-id uint))
    (begin
        (asserts! (is-valid-proposal-id proposal-id) err-invalid-proposal-id)
        (let (
            (participant-data (unwrap! (get-participant-analytics tx-sender) (err u106)))
            (rewards-data (unwrap! (map-get? engagement-rewards {engagement-type: "proposal"}) (err u107)))
            (new-score (calculate-weighted-score 
                (get base-score rewards-data) 
                (get scaling-factor rewards-data) 
                (get proposals-launched participant-data)
            ))
        )
        (begin
            (asserts! (is-none (map-get? proposal-registry proposal-id)) err-invalid-parameter)
            (map-set proposal-registry proposal-id {
                originator: tx-sender,
                state: "active",
                vote-count: u0,
                launched-at: stacks-block-height
            })
            (ok (map-set participant-analytics tx-sender (merge participant-data {
                reputation-score: (+ (get reputation-score participant-data) new-score),
                proposals-launched: (+ (get proposals-launched participant-data) u1),
                last-engagement: stacks-block-height
            })))
        ))
    )
)

(define-public (log-vote (proposal-id uint))
    (begin
        (asserts! (is-valid-proposal-id proposal-id) err-invalid-proposal-id)
        (let (
            (participant-data (unwrap! (get-participant-analytics tx-sender) (err u106)))
            (rewards-data (unwrap! (map-get? engagement-rewards {engagement-type: "vote"}) (err u107)))
            (proposal-data (unwrap! (map-get? proposal-registry proposal-id) (err u108)))
            (new-score (calculate-weighted-score 
                (get base-score rewards-data) 
                (get scaling-factor rewards-data) 
                (get votes-cast participant-data)
            ))
            (new-vote-count (+ (get vote-count proposal-data) u1))
        )
        (begin
            (asserts! (is-eq (get state proposal-data) "active") err-invalid-parameter)
            (map-set proposal-registry proposal-id 
                (merge proposal-data {vote-count: new-vote-count}))
            (ok (map-set participant-analytics tx-sender (merge participant-data {
                reputation-score: (+ (get reputation-score participant-data) new-score),
                votes-cast: (+ (get votes-cast participant-data) u1),
                vote-participation-rate: (calculate-engagement-rate 
                    (+ (get votes-cast participant-data) u1) 
                    (get proposals-launched participant-data)
                ),
                last-engagement: stacks-block-height
            })))
        ))
    )
)

(define-public (update-proposal-state (proposal-id uint) (new-state (string-ascii 12)))
    (begin
        (asserts! (is-valid-proposal-id proposal-id) err-invalid-proposal-id)
        (let (
            (proposal-data (unwrap! (map-get? proposal-registry proposal-id) (err u108)))
            (originator-data (unwrap! (get-participant-analytics (get originator proposal-data)) (err u109)))
        )
        (begin
            (asserts! (is-eq tx-sender admin) err-admin-only)
            (asserts! (or (is-eq new-state "successful") (is-eq new-state "failed")) err-invalid-parameter)
            (if (is-eq new-state "successful")
                (map-set participant-analytics (get originator proposal-data) 
                    (merge originator-data {
                        successful-proposals: (+ (get successful-proposals originator-data) u1),
                        reputation-score: (+ (get reputation-score originator-data) u50)
                    })
                )
                true
            )
            (ok (map-set proposal-registry proposal-id 
                (merge proposal-data {state: new-state})))
        ))
    )
)

(define-public (give-community-endorsement (participant principal))
    (let (
        (recipient-data (unwrap! (get-participant-analytics participant) (err u110)))
    )
    (begin
        (asserts! (not (is-eq tx-sender participant)) err-access-denied)
        (asserts! (is-valid-principal participant) err-invalid-parameter)
        (ok (map-set participant-analytics participant (merge recipient-data {
            community-endorsements: (+ (get community-endorsements recipient-data) u1),
            reputation-score: (+ (get reputation-score recipient-data) u5)
        })))
    ))
)

;; New Functionality 1: Reputation Delegation System
(define-public (delegate-reputation (delegate principal) (power-percentage uint))
    (let (
        (delegator-data (unwrap! (get-participant-analytics tx-sender) err-participant-not-found))
        (current-reputation (unwrap! (get-current-reputation tx-sender) err-participant-not-found))
        (delegation-power (/ (* current-reputation power-percentage) u100))
    )
    (begin
        (asserts! (not (is-eq tx-sender delegate)) err-access-denied)
        (asserts! (is-valid-principal delegate) err-invalid-parameter)
        (asserts! (and (> power-percentage u0) (<= power-percentage u50)) err-invalid-parameter)
        (asserts! (>= current-reputation u100) err-invalid-parameter)
        (asserts! (is-none (map-get? reputation-delegation tx-sender)) err-delegation-exists)
        (ok (map-set reputation-delegation tx-sender {
            delegate: delegate,
            delegation-power: delegation-power,
            active: true,
            created-at: stacks-block-height
        }))
    ))
)

(define-public (revoke-delegation)
    (let (
        (delegation-data (unwrap! (map-get? reputation-delegation tx-sender) err-invalid-parameter))
    )
    (begin
        (asserts! (get active delegation-data) err-invalid-parameter)
        (ok (map-set reputation-delegation tx-sender 
            (merge delegation-data {active: false})))
    ))
)

(define-public (vote-with-delegation (proposal-id uint) (delegator principal))
    (let (
        (delegation-data (unwrap! (map-get? reputation-delegation delegator) err-invalid-parameter))
        (participant-data (unwrap! (get-participant-analytics tx-sender) err-participant-not-found))
        (proposal-data (unwrap! (map-get? proposal-registry proposal-id) err-invalid-parameter))
        (bonus-score u10)
    )
    (begin
        (asserts! (is-valid-proposal-id proposal-id) err-invalid-proposal-id)
        (asserts! (is-valid-principal delegator) err-invalid-parameter)
        (asserts! (is-eq tx-sender (get delegate delegation-data)) err-access-denied)
        (asserts! (get active delegation-data) err-invalid-parameter)
        (asserts! (is-eq (get state proposal-data) "active") err-invalid-parameter)
        (map-set proposal-registry proposal-id 
            (merge proposal-data {vote-count: (+ (get vote-count proposal-data) u1)}))
        (ok (map-set participant-analytics tx-sender (merge participant-data {
            reputation-score: (+ (get reputation-score participant-data) bonus-score),
            votes-cast: (+ (get votes-cast participant-data) u1),
            last-engagement: stacks-block-height
        })))
    ))
)

;; New Functionality 2: Reputation Milestone System
(define-public (claim-milestone-reward (milestone-level uint))
    (let (
        (participant-data (unwrap! (get-participant-analytics tx-sender) err-participant-not-found))
        (current-reputation (unwrap! (get-current-reputation tx-sender) err-participant-not-found))
        (existing-milestone (map-get? milestone-achievements {participant: tx-sender, milestone-level: milestone-level}))
    )
    (begin
        (asserts! (is-valid-milestone-level milestone-level) err-invalid-parameter)
        (asserts! (is-none existing-milestone) err-invalid-parameter)
        (let (
            (required-reputation (unwrap! (calculate-milestone-requirement milestone-level) err-arithmetic-overflow))
            (milestone-bonus (unwrap! (calculate-milestone-bonus milestone-level) err-arithmetic-overflow))
        )
        (begin
            (asserts! (>= current-reputation required-reputation) err-milestone-not-reached)
            (map-set milestone-achievements 
                {participant: tx-sender, milestone-level: milestone-level}
                {
                    achieved-at: stacks-block-height,
                    bonus-awarded: milestone-bonus,
                    verified: true
                })
            (ok (map-set participant-analytics tx-sender (merge participant-data {
                reputation-score: (+ (get reputation-score participant-data) milestone-bonus)
            })))
        ))
    ))
)

(define-public (verify-milestone-achievement (participant principal) (milestone-level uint))
    (begin
        (asserts! (is-eq tx-sender admin) err-admin-only)
        (asserts! (is-valid-principal participant) err-invalid-parameter)
        (asserts! (is-valid-milestone-level milestone-level) err-invalid-parameter)
        (let (
            (milestone-data (unwrap! (map-get? milestone-achievements {participant: participant, milestone-level: milestone-level}) err-invalid-parameter))
            (participant-data (unwrap! (get-participant-analytics participant) err-participant-not-found))
            (verification-bonus u25)
        )
        (begin
            (asserts! (not (get verified milestone-data)) err-invalid-parameter)
            (map-set milestone-achievements 
                {participant: participant, milestone-level: milestone-level}
                (merge milestone-data {verified: true}))
            (ok (map-set participant-analytics participant (merge participant-data {
                reputation-score: (+ (get reputation-score participant-data) verification-bonus)
            })))
        ))
    )
)

;; Enhanced Private Functions

(define-private (calculate-weighted-score (base uint) (scaling-factor uint) (count uint))
    (let (
        (engagement-bonus (if (> count u10) u2 u1))
    )
    (* base (* scaling-factor engagement-bonus))
    )
)

(define-private (calculate-engagement-rate (votes uint) (total-proposals uint))
    (if (> total-proposals u0)
        (* (/ votes total-proposals) u100)
        u0
    )
)

(define-private (calculate-deterioration (initial-score uint) (blocks-elapsed uint))
    (let (
        (deterioration-rate (/ blocks-elapsed u1000))
        (minimum-score (/ initial-score u10))
        (deteriorated-score (if (> deterioration-rate u0)
            (/ initial-score deterioration-rate)
            initial-score))
    )
    (if (< deteriorated-score minimum-score)
        minimum-score
        deteriorated-score)
    )
)

(define-private (calculate-milestone-requirement (milestone-level uint))
    (let (
        (base-requirement u100)
        (level-multiplier (* milestone-level milestone-level))
    )
    (ok (* base-requirement level-multiplier))
    )
)

(define-private (calculate-milestone-bonus (milestone-level uint))
    (let (
        (base-bonus u50)
    )
    (ok (* base-bonus milestone-level))
    )
)

;; Enhanced Read-only Functions

(define-read-only (get-participant-analytics (participant principal))
    (map-get? participant-analytics participant)
)

(define-read-only (get-proposal-data (proposal-id uint))
    (map-get? proposal-registry proposal-id)
)

(define-read-only (get-engagement-rewards (engagement-type (string-ascii 24)))
    (map-get? engagement-rewards {engagement-type: engagement-type})
)

(define-read-only (get-current-reputation (participant principal))
    (let (
        (participant-data (unwrap! (get-participant-analytics participant) err-participant-not-found))
        (blocks-inactive (- stacks-block-height (get last-engagement participant-data)))
        (base-score (get reputation-score participant-data))
        (engagement-bonus (if (> (get vote-participation-rate participant-data) u75) u50 u0))
        (success-bonus (* (get successful-proposals participant-data) u25))
    )
    (ok (+ 
        (+ (calculate-deterioration base-score blocks-inactive) engagement-bonus)
        success-bonus
    )))
)

(define-read-only (get-delegation-info (participant principal))
    (map-get? reputation-delegation participant)
)

(define-read-only (get-milestone-achievement (participant principal) (milestone-level uint))
    (map-get? milestone-achievements {participant: participant, milestone-level: milestone-level})
)

(define-read-only (get-effective-voting-power (participant principal))
    (let (
        (base-reputation (unwrap! (get-current-reputation participant) err-participant-not-found))
        (delegation-data (map-get? reputation-delegation participant))
        (delegated-power (if (is-some delegation-data)
            (if (get active (unwrap-panic delegation-data))
                (get delegation-power (unwrap-panic delegation-data))
                u0)
            u0))
    )
    (ok (- base-reputation delegated-power))
    )
)

;; Administrative Functions

(define-public (adjust-reward-parameters 
    (engagement-type (string-ascii 24)) 
    (base-score uint) 
    (scaling-factor uint) 
    (minimum-threshold uint)
)
    (begin
        (asserts! (is-eq tx-sender admin) err-admin-only)
        (asserts! (is-valid-engagement engagement-type) err-invalid-activity)
        (asserts! (is-valid-score base-score) err-invalid-parameter)
        (asserts! (is-valid-score scaling-factor) err-invalid-parameter)
        (asserts! (is-valid-score minimum-threshold) err-invalid-parameter)
        (ok (map-set engagement-rewards 
            {engagement-type: engagement-type} 
            {
                base-score: base-score,
                scaling-factor: scaling-factor,
                minimum-threshold: minimum-threshold
            }
        ))
    )
)