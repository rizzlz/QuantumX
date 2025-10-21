
;; title: QuantumX
;; version: 1.0.0
;; summary: Tokenized basket representing quantum computing breakthroughs, research milestones, and commercialization progress
;; description: A smart contract that manages a tokenized basket tracking quantum computing achievements,
;;              research progress, and commercial adoption metrics. Allows staking, milestone tracking,
;;              and governance over the quantum computing index.

;; traits
;;

;; token definitions
;; SIP-010 compliant fungible token for QuantumX
(define-fungible-token quantum-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-milestone-not-found (err u104))
(define-constant err-milestone-already-exists (err u105))
(define-constant err-invalid-category (err u106))
(define-constant err-already-voted (err u107))
(define-constant err-voting-closed (err u108))

;; Initial token supply (100 million tokens with 6 decimals)
(define-constant total-supply u100000000000000)

;; Milestone categories
(define-constant category-breakthrough u1)
(define-constant category-research u2)
(define-constant category-commercialization u3)

;; data vars
;;
(define-data-var token-name (string-ascii 32) "QuantumX Token")
(define-data-var token-symbol (string-ascii 10) "QXC")
(define-data-var token-uri (optional (string-utf8 256)) none)
(define-data-var token-decimals uint u6)

;; Milestone counter
(define-data-var milestone-counter uint u0)

;; Governance
(define-data-var proposal-counter uint u0)
(define-data-var min-stake-for-voting uint u1000000) ;; 1 token minimum

;; data maps
;;
;; Track token balances
(define-map balances principal uint)

;; Track staked tokens
(define-map staked-balances principal uint)

;; Milestone tracking
(define-map milestones
  uint
  {
    title: (string-utf8 256),
    description: (string-utf8 1024),
    category: uint,
    achievement-date: uint,
    impact-score: uint,
    verified: bool,
    verifier: (optional principal)
  }
)

;; Proposal tracking for governance
(define-map proposals
  uint
  {
    proposer: principal,
    title: (string-utf8 256),
    description: (string-utf8 1024),
    milestone-id: uint,
    votes-for: uint,
    votes-against: uint,
    active: bool,
    created-at: uint
  }
)

;; Track votes per proposal per user
(define-map proposal-votes
  { proposal-id: uint, voter: principal }
  { vote: bool }
)

;; Track total value locked in quantum projects
(define-map quantum-metrics
  (string-ascii 32)
  uint
)

;; public functions
;;

;; Initialize the contract - mint initial supply to contract owner
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (try! (ft-mint? quantum-token total-supply contract-owner))
    (map-set balances contract-owner total-supply)
    ;; Initialize base metrics
    (map-set quantum-metrics "total-breakthroughs" u0)
    (map-set quantum-metrics "total-research" u0)
    (map-set quantum-metrics "total-commercial" u0)
    (ok true)
  )
)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-authorized)
    (asserts! (>= (get-balance sender) amount) err-insufficient-balance)
    (asserts! (> amount u0) err-invalid-amount)

    (try! (ft-transfer? quantum-token amount sender recipient))
    (map-set balances sender (- (get-balance sender) amount))
    (map-set balances recipient (+ (get-balance recipient) amount))

    (print {
      event: "transfer",
      sender: sender,
      recipient: recipient,
      amount: amount,
      memo: memo
    })
    (ok true)
  )
)

;; Stake tokens to participate in governance
(define-public (stake (amount uint))
  (let
    (
      (current-balance (get-balance tx-sender))
      (current-stake (get-staked-balance tx-sender))
    )
    (asserts! (>= current-balance amount) err-insufficient-balance)
    (asserts! (> amount u0) err-invalid-amount)

    (map-set balances tx-sender (- current-balance amount))
    (map-set staked-balances tx-sender (+ current-stake amount))

    (print {
      event: "stake",
      user: tx-sender,
      amount: amount
    })
    (ok true)
  )
)

;; Unstake tokens
(define-public (unstake (amount uint))
  (let
    (
      (current-stake (get-staked-balance tx-sender))
      (current-balance (get-balance tx-sender))
    )
    (asserts! (>= current-stake amount) err-insufficient-balance)
    (asserts! (> amount u0) err-invalid-amount)

    (map-set staked-balances tx-sender (- current-stake amount))
    (map-set balances tx-sender (+ current-balance amount))

    (print {
      event: "unstake",
      user: tx-sender,
      amount: amount
    })
    (ok true)
  )
)

;; Add a new milestone (restricted to contract owner)
(define-public (add-milestone
  (title (string-utf8 256))
  (description (string-utf8 1024))
  (category uint)
  (achievement-date uint)
  (impact-score uint))
  (let
    (
      (new-id (+ (var-get milestone-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (or (is-eq category category-breakthrough)
                  (or (is-eq category category-research)
                      (is-eq category category-commercialization)))
              err-invalid-category)

    (map-set milestones new-id {
      title: title,
      description: description,
      category: category,
      achievement-date: achievement-date,
      impact-score: impact-score,
      verified: false,
      verifier: none
    })

    (var-set milestone-counter new-id)

    ;; Update category metrics
    (if (is-eq category category-breakthrough)
      (map-set quantum-metrics "total-breakthroughs"
        (+ (default-to u0 (map-get? quantum-metrics "total-breakthroughs")) u1))
      (if (is-eq category category-research)
        (map-set quantum-metrics "total-research"
          (+ (default-to u0 (map-get? quantum-metrics "total-research")) u1))
        (map-set quantum-metrics "total-commercial"
          (+ (default-to u0 (map-get? quantum-metrics "total-commercial")) u1))
      )
    )

    (print {
      event: "milestone-added",
      milestone-id: new-id,
      category: category,
      impact-score: impact-score
    })
    (ok new-id)
  )
)

;; Verify a milestone (restricted to contract owner)
(define-public (verify-milestone (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones milestone-id) err-milestone-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set milestones milestone-id (merge milestone {
      verified: true,
      verifier: (some tx-sender)
    }))

    (print {
      event: "milestone-verified",
      milestone-id: milestone-id,
      verifier: tx-sender
    })
    (ok true)
  )
)

;; Create a proposal for milestone validation (requires staking)
(define-public (create-proposal
  (title (string-utf8 256))
  (description (string-utf8 1024))
  (milestone-id uint))
  (let
    (
      (new-proposal-id (+ (var-get proposal-counter) u1))
      (staked-amount (get-staked-balance tx-sender))
    )
    (asserts! (>= staked-amount (var-get min-stake-for-voting)) err-not-authorized)
    (asserts! (is-some (map-get? milestones milestone-id)) err-milestone-not-found)

    (map-set proposals new-proposal-id {
      proposer: tx-sender,
      title: title,
      description: description,
      milestone-id: milestone-id,
      votes-for: u0,
      votes-against: u0,
      active: true,
      created-at: block-height
    })

    (var-set proposal-counter new-proposal-id)

    (print {
      event: "proposal-created",
      proposal-id: new-proposal-id,
      proposer: tx-sender,
      milestone-id: milestone-id
    })
    (ok new-proposal-id)
  )
)

;; Vote on a proposal (requires staking)
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-milestone-not-found))
      (staked-amount (get-staked-balance tx-sender))
      (vote-key { proposal-id: proposal-id, voter: tx-sender })
    )
    (asserts! (>= staked-amount (var-get min-stake-for-voting)) err-not-authorized)
    (asserts! (get active proposal) err-voting-closed)
    (asserts! (is-none (map-get? proposal-votes vote-key)) err-already-voted)

    (map-set proposal-votes vote-key { vote: vote-for })

    (if vote-for
      (map-set proposals proposal-id (merge proposal {
        votes-for: (+ (get votes-for proposal) staked-amount)
      }))
      (map-set proposals proposal-id (merge proposal {
        votes-against: (+ (get votes-against proposal) staked-amount)
      }))
    )

    (print {
      event: "vote-cast",
      proposal-id: proposal-id,
      voter: tx-sender,
      vote-for: vote-for,
      voting-power: staked-amount
    })
    (ok true)
  )
)

;; Close a proposal (restricted to contract owner)
(define-public (close-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-milestone-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active proposal) err-voting-closed)

    (map-set proposals proposal-id (merge proposal {
      active: false
    }))

    (print {
      event: "proposal-closed",
      proposal-id: proposal-id,
      votes-for: (get votes-for proposal),
      votes-against: (get votes-against proposal)
    })
    (ok true)
  )
)

;; Update token URI
(define-public (set-token-uri (new-uri (string-utf8 256)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set token-uri (some new-uri))
    (ok true)
  )
)

;; read only functions
;;

;; Get token name
(define-read-only (get-name)
  (ok (var-get token-name))
)

;; Get token symbol
(define-read-only (get-symbol)
  (ok (var-get token-symbol))
)

;; Get token decimals
(define-read-only (get-decimals)
  (ok (var-get token-decimals))
)

;; Get token balance
(define-read-only (get-balance (account principal))
  (default-to u0 (map-get? balances account))
)

;; Get staked balance
(define-read-only (get-staked-balance (account principal))
  (default-to u0 (map-get? staked-balances account))
)

;; Get total balance (liquid + staked)
(define-read-only (get-total-balance (account principal))
  (+ (get-balance account) (get-staked-balance account))
)

;; Get token URI
(define-read-only (get-token-uri)
  (ok (var-get token-uri))
)

;; Get total supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply quantum-token))
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones milestone-id)
)

;; Get total milestone count
(define-read-only (get-milestone-count)
  (ok (var-get milestone-counter))
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

;; Get total proposal count
(define-read-only (get-proposal-count)
  (ok (var-get proposal-counter))
)

;; Check if user has voted on a proposal
(define-read-only (has-voted (proposal-id uint) (voter principal))
  (is-some (map-get? proposal-votes { proposal-id: proposal-id, voter: voter }))
)

;; Get quantum metric
(define-read-only (get-quantum-metric (metric-name (string-ascii 32)))
  (default-to u0 (map-get? quantum-metrics metric-name))
)

;; Get category statistics
(define-read-only (get-category-stats)
  (ok {
    breakthroughs: (get-quantum-metric "total-breakthroughs"),
    research: (get-quantum-metric "total-research"),
    commercialization: (get-quantum-metric "total-commercial"),
    total-milestones: (var-get milestone-counter)
  })
)

;; Check if address is contract owner
(define-read-only (is-contract-owner (address principal))
  (is-eq address contract-owner)
)

;; private functions
;;

;; Helper function to validate category
(define-private (is-valid-category (category uint))
  (or (is-eq category category-breakthrough)
      (or (is-eq category category-research)
          (is-eq category category-commercialization)))
)
