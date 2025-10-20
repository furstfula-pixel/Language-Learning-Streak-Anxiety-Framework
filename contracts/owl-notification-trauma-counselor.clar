;; title: owl-notification-trauma-counselor
;; version: 1.0.0
;; summary: Processes psychological damage from disappointed green owl after 347-day streak breaks
;; description: A comprehensive trauma counseling system for language learning streak anxiety

;; traits
;;

;; token definitions
;;

;; constants
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-USER (err u101))
(define-constant ERR-ALREADY-REGISTERED (err u102))
(define-constant ERR-NOT-FOUND (err u103))
(define-constant ERR-INVALID-SESSION (err u104))
(define-constant ERR-SESSION-LIMIT (err u105))
(define-constant ERR-INVALID-TRAUMA-LEVEL (err u106))
(define-constant ERR-INVALID-GROUP (err u107))
(define-constant ERR-GROUP-FULL (err u108))
(define-constant ERR-INSUFFICIENT-PROGRESS (err u109))

(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-SESSIONS-PER-DAY u5)
(define-constant MAX-GROUP-SIZE u12)
(define-constant MIN-TRAUMA-LEVEL u1)
(define-constant MAX-TRAUMA-LEVEL u10)
(define-constant RECOVERY-THRESHOLD u7)
(define-constant HEALING-SESSION-COST u10)
(define-constant GROUP-CREATION-COST u50)

;; data vars
(define-data-var total-users uint u0)
(define-data-var total-sessions uint u0)
(define-data-var total-groups uint u0)
(define-data-var next-group-id uint u1)
(define-data-var emergency-mode bool false)

;; data maps
(define-map user-profiles
  principal
  {
    anxiety-level: uint,
    streak-lost: uint,
    days-without-owl: uint,
    trauma-score: uint,
    recovery-progress: uint,
    sessions-today: uint,
    last-session-block: uint,
    total-sessions: uint,
    support-group-id: (optional uint),
    joined-block: uint,
    healing-tokens: uint,
    intervention-alerts: bool
  }
)

(define-map therapy-sessions
  { user: principal, session-id: uint }
  {
    session-type: (string-ascii 50),
    trauma-before: uint,
    trauma-after: uint,
    duration-minutes: uint,
    effectiveness-score: uint,
    therapist-notes: (string-ascii 200),
    session-block: uint,
    follow-up-needed: bool,
    recovery-milestone: bool
  }
)

(define-map support-groups
  uint
  {
    group-name: (string-ascii 100),
    creator: principal,
    members: (list 12 principal),
    current-size: uint,
    focus-area: (string-ascii 50),
    meeting-frequency: uint,
    created-block: uint,
    total-meetings: uint,
    healing-ritual-active: bool,
    group-trauma-average: uint
  }
)

(define-map group-memberships
  principal
  uint
)

(define-map daily-check-ins
  { user: principal, check-in-date: uint }
  {
    morning-anxiety: uint,
    evening-recovery: uint,
    owl-dream-count: uint,
    avoidance-behaviors: uint,
    positive-affirmations: uint,
    streak-mentions: uint,
    healing-activities: (list 5 (string-ascii 30))
  }
)

(define-map intervention-triggers
  principal
  {
    high-anxiety-alerts: uint,
    streak-obsession-score: uint,
    social-withdrawal-level: uint,
    notification-trauma-severity: uint,
    last-intervention-block: uint,
    intervention-success-rate: uint,
    emergency-contacts: (list 3 principal)
  }
)

;; public functions

;; Register a new user for trauma counseling services
(define-public (register-user (initial-anxiety uint) (streak-lost uint) (enable-alerts bool))
  (let (
    (caller tx-sender)
    (existing-user (map-get? user-profiles caller))
  )
    (asserts! (is-none existing-user) ERR-ALREADY-REGISTERED)
    (asserts! (and (>= initial-anxiety MIN-TRAUMA-LEVEL) (<= initial-anxiety MAX-TRAUMA-LEVEL)) ERR-INVALID-TRAUMA-LEVEL)
    (map-set user-profiles caller {
      anxiety-level: initial-anxiety,
      streak-lost: streak-lost,
      days-without-owl: u0,
      trauma-score: (* initial-anxiety streak-lost),
      recovery-progress: u0,
      sessions-today: u0,
      last-session-block: u0,
      total-sessions: u0,
      support-group-id: none,
      joined-block: stacks-block-height,
      healing-tokens: u0,
      intervention-alerts: enable-alerts
    })
    (var-set total-users (+ (var-get total-users) u1))
    (ok "User registered for trauma counseling services")
  )
)

;; Start a therapy session
(define-public (start-therapy-session (session-type (string-ascii 50)))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-profiles caller) ERR-INVALID-USER))
    (sessions-today (get sessions-today user-data))
    (session-id (+ (get total-sessions user-data) u1))
  )
    (asserts! (< sessions-today MAX-SESSIONS-PER-DAY) ERR-SESSION-LIMIT)
    (map-set therapy-sessions { user: caller, session-id: session-id } {
      session-type: session-type,
      trauma-before: (get anxiety-level user-data),
      trauma-after: u0,
      duration-minutes: u0,
      effectiveness-score: u0,
      therapist-notes: "",
      session-block: stacks-block-height,
      follow-up-needed: false,
      recovery-milestone: false
    })
    (map-set user-profiles caller (merge user-data {
      sessions-today: (+ sessions-today u1),
      last-session-block: stacks-block-height,
      total-sessions: session-id
    }))
    (var-set total-sessions (+ (var-get total-sessions) u1))
    (ok session-id)
  )
)

;; Complete a therapy session with results
(define-public (complete-session (session-id uint) (trauma-after uint) (duration uint) (notes (string-ascii 200)))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-profiles caller) ERR-INVALID-USER))
    (session-key { user: caller, session-id: session-id })
    (session-data (unwrap! (map-get? therapy-sessions session-key) ERR-INVALID-SESSION))
    (trauma-improvement (- (get trauma-before session-data) trauma-after))
    (effectiveness (if (> trauma-improvement u0) (* trauma-improvement u2) u1))
    (milestone-reached (and (>= (get recovery-progress user-data) RECOVERY-THRESHOLD) (> trauma-improvement u2)))
  )
    (asserts! (<= trauma-after MAX-TRAUMA-LEVEL) ERR-INVALID-TRAUMA-LEVEL)
    (map-set therapy-sessions session-key (merge session-data {
      trauma-after: trauma-after,
      duration-minutes: duration,
      effectiveness-score: effectiveness,
      therapist-notes: notes,
      follow-up-needed: (> trauma-after u6),
      recovery-milestone: milestone-reached
    }))
    (map-set user-profiles caller (merge user-data {
      anxiety-level: trauma-after,
      recovery-progress: (+ (get recovery-progress user-data) effectiveness),
      healing-tokens: (+ (get healing-tokens user-data) effectiveness)
    }))
    (ok { trauma-improvement: trauma-improvement, milestone-reached: milestone-reached })
  )
)

;; Create a support group
(define-public (create-support-group (group-name (string-ascii 100)) (focus-area (string-ascii 50)))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-profiles caller) ERR-INVALID-USER))
    (group-id (var-get next-group-id))
  )
    (asserts! (>= (get healing-tokens user-data) GROUP-CREATION-COST) ERR-INSUFFICIENT-PROGRESS)
    (map-set support-groups group-id {
      group-name: group-name,
      creator: caller,
      members: (list caller),
      current-size: u1,
      focus-area: focus-area,
      meeting-frequency: u7,
      created-block: stacks-block-height,
      total-meetings: u0,
      healing-ritual-active: false,
      group-trauma-average: (get anxiety-level user-data)
    })
    (map-set group-memberships caller group-id)
    (map-set user-profiles caller (merge user-data {
      support-group-id: (some group-id),
      healing-tokens: (- (get healing-tokens user-data) GROUP-CREATION-COST)
    }))
    (var-set next-group-id (+ group-id u1))
    (var-set total-groups (+ (var-get total-groups) u1))
    (ok group-id)
  )
)

;; Join a support group
(define-public (join-support-group (group-id uint))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-profiles caller) ERR-INVALID-USER))
    (group-data (unwrap! (map-get? support-groups group-id) ERR-NOT-FOUND))
    (current-members (get members group-data))
    (new-size (+ (get current-size group-data) u1))
  )
    (asserts! (is-none (get support-group-id user-data)) ERR-ALREADY-REGISTERED)
    (asserts! (<= new-size MAX-GROUP-SIZE) ERR-GROUP-FULL)
    (map-set support-groups group-id (merge group-data {
      members: (unwrap! (as-max-len? (append current-members caller) u12) ERR-GROUP-FULL),
      current-size: new-size
    }))
    (map-set group-memberships caller group-id)
    (map-set user-profiles caller (merge user-data {
      support-group-id: (some group-id)
    }))
    (ok "Successfully joined support group")
  )
)

;; Submit daily check-in
(define-public (daily-check-in (morning-anxiety uint) (evening-recovery uint) (owl-dreams uint))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-profiles caller) ERR-INVALID-USER))
    (check-in-date (/ stacks-block-height u144))
  )
    (asserts! (and (<= morning-anxiety MAX-TRAUMA-LEVEL) (<= evening-recovery MAX-TRAUMA-LEVEL)) ERR-INVALID-TRAUMA-LEVEL)
    (map-set daily-check-ins { user: caller, check-in-date: check-in-date } {
      morning-anxiety: morning-anxiety,
      evening-recovery: evening-recovery,
      owl-dream-count: owl-dreams,
      avoidance-behaviors: u0,
      positive-affirmations: u0,
      streak-mentions: u0,
      healing-activities: (list)
    })
    (if (> morning-anxiety u7)
      (begin
        (try! (trigger-intervention caller))
        (ok "Daily check-in completed successfully with intervention"))
      (ok "Daily check-in completed successfully"))
  )
)

;; Trigger emergency intervention
(define-public (trigger-intervention (user principal))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-profiles user) ERR-INVALID-USER))
    (intervention-data (default-to {
      high-anxiety-alerts: u0,
      streak-obsession-score: u0,
      social-withdrawal-level: u0,
      notification-trauma-severity: u0,
      last-intervention-block: u0,
      intervention-success-rate: u0,
      emergency-contacts: (list)
    } (map-get? intervention-triggers user)))
  )
    (asserts! (or (is-eq caller user) (is-eq caller CONTRACT-OWNER) (get intervention-alerts user-data)) ERR-UNAUTHORIZED)
    (map-set intervention-triggers user (merge intervention-data {
      high-anxiety-alerts: (+ (get high-anxiety-alerts intervention-data) u1),
      last-intervention-block: stacks-block-height,
      notification-trauma-severity: (get anxiety-level user-data)
    }))
    (if (> (get anxiety-level user-data) u8)
      (var-set emergency-mode true)
      (var-set emergency-mode false))
    (ok "Intervention triggered - emergency support activated")
  )
)

;; read only functions

;; Get user trauma profile
(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles user)
)

;; Get therapy session details
(define-read-only (get-session-details (user principal) (session-id uint))
  (map-get? therapy-sessions { user: user, session-id: session-id })
)

;; Get support group information
(define-read-only (get-support-group (group-id uint))
  (map-get? support-groups group-id)
)

;; Calculate trauma recovery percentage
(define-read-only (calculate-recovery-percentage (user principal))
  (match (map-get? user-profiles user)
    user-data
    (let (
      (initial-trauma (get trauma-score user-data))
      (current-anxiety (get anxiety-level user-data))
      (recovery-progress (get recovery-progress user-data))
    )
      (some (if (> initial-trauma u0)
        (/ (* (- initial-trauma current-anxiety) u100) initial-trauma)
        u0
      ))
    )
    none
  )
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-users: (var-get total-users),
    total-sessions: (var-get total-sessions),
    total-groups: (var-get total-groups),
    emergency-mode: (var-get emergency-mode)
  }
)

;; Check if intervention is needed
(define-read-only (check-intervention-needed (user principal))
  (match (map-get? user-profiles user)
    user-data
    (let (
      (anxiety (get anxiety-level user-data))
      (days-without-progress (- stacks-block-height (get last-session-block user-data)))
    )
      (some (or (> anxiety u8) (> days-without-progress u1008)))
    )
    none
  )
)

;; private functions

;; Calculate session effectiveness
(define-private (calculate-session-effectiveness (trauma-before uint) (trauma-after uint) (duration uint))
  (let (
    (trauma-reduction (if (>= trauma-before trauma-after) (- trauma-before trauma-after) u0))
    (duration-bonus (if (>= duration u30) u2 u1))
  )
    (* trauma-reduction duration-bonus)
  )
)

;; Update group trauma average
(define-private (update-group-average (group-id uint))
  (match (map-get? support-groups group-id)
    group-data
    (let (
      (members (get members group-data))
      (total-anxiety (fold calculate-member-anxiety members u0))
      (group-size (get current-size group-data))
      (new-average (if (> group-size u0) (/ total-anxiety group-size) u0))
    )
      (map-set support-groups group-id (merge group-data {
        group-trauma-average: new-average
      }))
      true
    )
    false
  )
)

;; Helper function for calculating member anxiety
(define-private (calculate-member-anxiety (member principal) (running-total uint))
  (match (map-get? user-profiles member)
    user-data (+ running-total (get anxiety-level user-data))
    running-total
  )
)

