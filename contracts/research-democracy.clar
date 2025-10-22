;; Research Democracy Contract
;; Facilitates patient input into research priorities and funding allocation decisions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-already-exists (err u203))
(define-constant err-invalid-amount (err u204))
(define-constant err-insufficient-balance (err u205))
(define-constant err-proposal-closed (err u206))
(define-constant err-already-voted (err u207))
(define-constant err-invalid-status (err u208))

;; Data Variables
(define-data-var total-members uint u0)
(define-data-var total-proposals uint u0)
(define-data-var total-projects uint u0)
(define-data-var community-treasury uint u0)
(define-data-var min-votes-required uint u10)

;; Data Maps

;; Community members
(define-map members
  principal
  {
    reputation-score: uint,
    joined-at: uint,
    proposals-submitted: uint,
    votes-cast: uint,
    active: bool
  }
)

;; Research proposals
(define-map proposals
  uint
  {
    proposer: principal,
    title: (string-ascii 200),
    description: (string-ascii 1000),
    funding-requested: uint,
    votes-for: uint,
    votes-against: uint,
    status: (string-ascii 20),
    created-at: uint,
    voting-deadline: uint
  }
)

;; Voting records
(define-map votes
  { proposal-id: uint, voter: principal }
  {
    vote: bool,
    weight: uint,
    voted-at: uint
  }
)

;; Community research projects
(define-map projects
  uint
  {
    proposal-id: uint,
    lead: principal,
    title: (string-ascii 200),
    funding-allocated: uint,
    funding-spent: uint,
    participants: uint,
    status: (string-ascii 20),
    started-at: uint,
    milestones-completed: uint
  }
)

;; Project milestones
(define-map milestones
  { project-id: uint, milestone-id: uint }
  {
    description: (string-ascii 500),
    funding-release: uint,
    completed: bool,
    completed-at: uint,
    verified-by: (optional principal)
  }
)

;; Peer reviews
(define-map peer-reviews
  { project-id: uint, reviewer: principal }
  {
    rating: uint,
    comments: (string-ascii 500),
    reviewed-at: uint,
    helpful-votes: uint
  }
)

;; Education resources
(define-map education-resources
  uint
  {
    title: (string-ascii 200),
    resource-type: (string-ascii 50),
    contributor: principal,
    access-count: uint,
    created-at: uint
  }
)

;; Read-only functions

(define-read-only (get-member (member principal))
  (map-get? members member)
)

(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-project (project-id uint))
  (map-get? projects project-id)
)

(define-read-only (get-milestone (project-id uint) (milestone-id uint))
  (map-get? milestones { project-id: project-id, milestone-id: milestone-id })
)

(define-read-only (get-peer-review (project-id uint) (reviewer principal))
  (map-get? peer-reviews { project-id: project-id, reviewer: reviewer })
)

(define-read-only (get-total-members)
  (var-get total-members)
)

(define-read-only (get-total-proposals)
  (var-get total-proposals)
)

(define-read-only (get-total-projects)
  (var-get total-projects)
)

(define-read-only (get-community-treasury)
  (var-get community-treasury)
)

(define-read-only (calculate-vote-weight (member principal))
  (match (map-get? members member)
    member-data (+ u1 (/ (get reputation-score member-data) u100))
    u1
  )
)

(define-read-only (check-proposal-passed (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal
      (and
        (>= (get votes-for proposal) (var-get min-votes-required))
        (> (get votes-for proposal) (get votes-against proposal))
      )
    false
  )
)

;; Public functions

;; Join as a community member
(define-public (join-community)
  (let
    (
      (member tx-sender)
    )
    (asserts! (is-none (map-get? members member)) err-already-exists)
    (map-set members member
      {
        reputation-score: u100,
        joined-at: stacks-block-height,
        proposals-submitted: u0,
        votes-cast: u0,
        active: true
      }
    )
    (var-set total-members (+ (var-get total-members) u1))
    (ok true)
  )
)

;; Submit a research proposal
(define-public (submit-proposal
    (title (string-ascii 200))
    (description (string-ascii 1000))
    (funding-requested uint)
    (voting-duration uint)
  )
  (let
    (
      (proposer tx-sender)
      (member-data (unwrap! (map-get? members proposer) err-unauthorized))
      (proposal-id (+ (var-get total-proposals) u1))
    )
    (asserts! (get active member-data) err-unauthorized)
    (asserts! (> funding-requested u0) err-invalid-amount)
    (asserts! (> voting-duration u0) err-invalid-amount)
    (map-set proposals proposal-id
      {
        proposer: proposer,
        title: title,
        description: description,
        funding-requested: funding-requested,
        votes-for: u0,
        votes-against: u0,
        status: "open",
        created-at: stacks-block-height,
        voting-deadline: (+ stacks-block-height voting-duration)
      }
    )
    (map-set members proposer
      (merge member-data
        { proposals-submitted: (+ (get proposals-submitted member-data) u1) }
      )
    )
    (var-set total-proposals proposal-id)
    (ok proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    (
      (voter tx-sender)
      (member-data (unwrap! (map-get? members voter) err-unauthorized))
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
      (vote-weight (calculate-vote-weight voter))
    )
    (asserts! (get active member-data) err-unauthorized)
    (asserts! (is-eq (get status proposal) "open") err-proposal-closed)
    (asserts! (<= stacks-block-height (get voting-deadline proposal)) err-proposal-closed)
    (asserts!
      (is-none (map-get? votes { proposal-id: proposal-id, voter: voter }))
      err-already-voted
    )
    (map-set votes { proposal-id: proposal-id, voter: voter }
      {
        vote: vote-for,
        weight: vote-weight,
        voted-at: stacks-block-height
      }
    )
    (if vote-for
      (map-set proposals proposal-id
        (merge proposal { votes-for: (+ (get votes-for proposal) vote-weight) })
      )
      (map-set proposals proposal-id
        (merge proposal { votes-against: (+ (get votes-against proposal) vote-weight) })
      )
    )
    (map-set members voter
      (merge member-data
        {
          votes-cast: (+ (get votes-cast member-data) u1),
          reputation-score: (+ (get reputation-score member-data) u10)
        }
      )
    )
    (ok true)
  )
)

;; Finalize proposal voting
(define-public (finalize-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
    )
    (asserts! (> stacks-block-height (get voting-deadline proposal)) err-invalid-status)
    (asserts! (is-eq (get status proposal) "open") err-proposal-closed)
    (if (check-proposal-passed proposal-id)
      (begin
        (map-set proposals proposal-id
          (merge proposal { status: "approved" })
        )
        (ok "approved")
      )
      (begin
        (map-set proposals proposal-id
          (merge proposal { status: "rejected" })
        )
        (ok "rejected")
      )
    )
  )
)

;; Create project from approved proposal
(define-public (create-project (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
      (project-id (+ (var-get total-projects) u1))
      (funding (get funding-requested proposal))
    )
    (asserts! (is-eq (get status proposal) "approved") err-invalid-status)
    (asserts! (>= (var-get community-treasury) funding) err-insufficient-balance)
    (map-set projects project-id
      {
        proposal-id: proposal-id,
        lead: (get proposer proposal),
        title: (get title proposal),
        funding-allocated: funding,
        funding-spent: u0,
        participants: u1,
        status: "active",
        started-at: stacks-block-height,
        milestones-completed: u0
      }
    )
    (var-set total-projects project-id)
    (ok project-id)
  )
)

;; Submit peer review
(define-public (submit-peer-review
    (project-id uint)
    (rating uint)
    (comments (string-ascii 500))
  )
  (let
    (
      (reviewer tx-sender)
      (member-data (unwrap! (map-get? members reviewer) err-unauthorized))
      (project (unwrap! (map-get? projects project-id) err-not-found))
    )
    (asserts! (get active member-data) err-unauthorized)
    (asserts! (<= rating u5) err-invalid-amount)
    (asserts!
      (is-none (map-get? peer-reviews { project-id: project-id, reviewer: reviewer }))
      err-already-exists
    )
    (map-set peer-reviews { project-id: project-id, reviewer: reviewer }
      {
        rating: rating,
        comments: comments,
        reviewed-at: stacks-block-height,
        helpful-votes: u0
      }
    )
    (map-set members reviewer
      (merge member-data
        { reputation-score: (+ (get reputation-score member-data) u20) }
      )
    )
    (ok true)
  )
)

;; Fund community treasury (owner only)
(define-public (fund-treasury (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (var-set community-treasury (+ (var-get community-treasury) amount))
    (ok true)
  )
)

;; Update member reputation (owner only)
(define-public (update-reputation (member principal) (new-reputation uint))
  (let
    (
      (member-data (unwrap! (map-get? members member) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set members member
      (merge member-data { reputation-score: new-reputation })
    )
    (ok true)
  )
)

;; Complete project milestone
(define-public (complete-milestone (project-id uint) (milestone-id uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-not-found))
      (milestone (unwrap! 
        (map-get? milestones { project-id: project-id, milestone-id: milestone-id })
        err-not-found
      ))
    )
    (asserts! (is-eq tx-sender (get lead project)) err-unauthorized)
    (asserts! (not (get completed milestone)) err-invalid-status)
    (map-set milestones { project-id: project-id, milestone-id: milestone-id }
      (merge milestone
        {
          completed: true,
          completed-at: stacks-block-height,
          verified-by: (some tx-sender)
        }
      )
    )
    (map-set projects project-id
      (merge project
        { milestones-completed: (+ (get milestones-completed project) u1) }
      )
    )
    (ok true)
  )
)

;; Set minimum votes required (owner only)
(define-public (set-min-votes (new-min uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-min u0) err-invalid-amount)
    (var-set min-votes-required new-min)
    (ok true)
  )
)

;; title: research-democracy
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

