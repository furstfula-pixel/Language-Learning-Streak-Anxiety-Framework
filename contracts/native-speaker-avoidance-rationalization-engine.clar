;; title: native-speaker-avoidance-rationalization-engine
;; version: 1.0.0
;; summary: Creates excuses for not practicing with actual humans despite 2 years of app-based 'fluency'
;; description: A comprehensive rationalization system for avoiding real conversation practice

;; traits
;;

;; token definitions
;;

;; constants
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-INVALID-USER (err u201))
(define-constant ERR-INVALID-EXCUSE-TYPE (err u202))
(define-constant ERR-DAILY-LIMIT-EXCEEDED (err u203))
(define-constant ERR-INSUFFICIENT-CONFIDENCE (err u204))
(define-constant ERR-INVALID-COMFORT-ZONE (err u205))
(define-constant ERR-EXPOSURE-NOT-FOUND (err u206))
(define-constant ERR-ALREADY-REGISTERED (err u207))
(define-constant ERR-INVALID-DIFFICULTY (err u208))
(define-constant ERR-THERAPY-REQUIRED (err u209))
(define-constant ERR-EXCUSE-OVERUSE (err u210))

(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-EXCUSES-PER-DAY u10)
(define-constant MIN-CONFIDENCE-LEVEL u1)
(define-constant MAX-CONFIDENCE-LEVEL u10)
(define-constant COMFORT-ZONE-EXPANSION-THRESHOLD u50)
(define-constant EXPOSURE-DIFFICULTY-SCALE u5)
(define-constant RATIONALIZATION-DECAY-RATE u2)
(define-constant BREAKTHROUGH-CONFIDENCE-BOOST u3)
(define-constant AVOIDANCE-PENALTY u1)

;; data vars
(define-data-var total-users uint u0)
(define-data-var total-excuses-generated uint u0)
(define-data-var total-exposure-attempts uint u0)
(define-data-var rationalization-effectiveness uint u85)
(define-data-var global-avoidance-rate uint u73)

;; data maps
(define-map user-avoidance-profiles
  principal
  {
    confidence-level: uint,
    comfort-zone-size: uint,
    avoidance-streak: uint,
    last-conversation-attempt: uint,
    total-excuses-used: uint,
    daily-excuse-count: uint,
    last-excuse-block: uint,
    social-anxiety-score: uint,
    preferred-excuse-categories: (list 5 (string-ascii 30)),
    rationalization-strength: uint,
    exposure-resistance: uint,
    app-fluency-delusion: uint
  }
)

(define-map excuse-library
  { category: (string-ascii 30), excuse-id: uint }
  {
    excuse-text: (string-ascii 200),
    believability-score: uint,
    usage-count: uint,
    effectiveness-rating: uint,
    social-acceptance: uint,
    guilt-mitigation: uint,
    created-block: uint,
    creator: principal,
    validation-votes: uint,
    overuse-warning: bool
  }
)

(define-map comfort-zone-metrics
  principal
  {
    safe-topics: (list 10 (string-ascii 40)),
    avoided-scenarios: (list 8 (string-ascii 50)),
    acceptable-interaction-duration: uint,
    preferred-interaction-method: (string-ascii 30),
    maximum-group-size: uint,
    cultural-barriers: uint,
    accent-comprehension-comfort: uint,
    formal-vs-informal-preference: uint,
    topic-complexity-tolerance: uint,
    error-embarrassment-level: uint
  }
)

(define-map exposure-therapy-log
  { user: principal, attempt-id: uint }
  {
    scenario-type: (string-ascii 40),
    difficulty-level: uint,
    duration-seconds: uint,
    success-rating: uint,
    anxiety-before: uint,
    anxiety-after: uint,
    breakthrough-achieved: bool,
    excuse-used-to-escape: (optional (string-ascii 200)),
    follow-up-avoidance-days: uint,
    confidence-gained: uint,
    attempt-block: uint
  }
)

(define-map rationalization-patterns
  principal
  {
    perfectionism-score: uint,
    imposter-syndrome-level: uint,
    cultural-anxiety: uint,
    accent-insecurity: uint,
    vocabulary-inadequacy-fear: uint,
    grammar-perfectionism: uint,
    fluency-false-confidence: uint,
    app-dependency-denial: uint,
    conversation-skill-overestimation: uint,
    native-speaker-intimidation: uint
  }
)

(define-map excuse-effectiveness-tracking
  { user: principal, excuse-category: (string-ascii 30) }
  {
    times-used: uint,
    success-rate: uint,
    guilt-reduction-average: uint,
    social-acceptance-rate: uint,
    long-term-satisfaction: uint,
    overuse-penalty: uint,
    alternative-suggestions: (list 3 (string-ascii 100))
  }
)

(define-map daily-avoidance-log
  { user: principal, log-date: uint }
  {
    opportunities-avoided: uint,
    excuses-generated: uint,
    comfort-zone-challenges: uint,
    rationalization-sessions: uint,
    confidence-fluctuation: uint,
    guilt-accumulation: uint,
    progress-regression: uint,
    motivation-decay: uint
  }
)

;; public functions

;; Register user for avoidance rationalization services
(define-public (register-avoidance-profile (initial-confidence uint) (comfort-zone-size uint) (social-anxiety uint))
  (let (
    (caller tx-sender)
    (existing-user (map-get? user-avoidance-profiles caller))
  )
    (asserts! (is-none existing-user) ERR-ALREADY-REGISTERED)
    (asserts! (and (>= initial-confidence MIN-CONFIDENCE-LEVEL) (<= initial-confidence MAX-CONFIDENCE-LEVEL)) ERR-INSUFFICIENT-CONFIDENCE)
    (asserts! (<= comfort-zone-size u100) ERR-INVALID-COMFORT-ZONE)
    (map-set user-avoidance-profiles caller {
      confidence-level: initial-confidence,
      comfort-zone-size: comfort-zone-size,
      avoidance-streak: u0,
      last-conversation-attempt: u0,
      total-excuses-used: u0,
      daily-excuse-count: u0,
      last-excuse-block: u0,
      social-anxiety-score: social-anxiety,
      preferred-excuse-categories: (list "technical-difficulties" "scheduling-conflicts" "preparation-needed" "cultural-barriers" "perfectionism"),
      rationalization-strength: (+ initial-confidence comfort-zone-size),
      exposure-resistance: social-anxiety,
      app-fluency-delusion: (/ (+ initial-confidence comfort-zone-size) u2)
    })
    (map-set rationalization-patterns caller {
      perfectionism-score: u7,
      imposter-syndrome-level: u6,
      cultural-anxiety: u5,
      accent-insecurity: u8,
      vocabulary-inadequacy-fear: u7,
      grammar-perfectionism: u9,
      fluency-false-confidence: u4,
      app-dependency-denial: u8,
      conversation-skill-overestimation: u6,
      native-speaker-intimidation: u9
    })
    (var-set total-users (+ (var-get total-users) u1))
    (ok "User registered for avoidance rationalization services")
  )
)

;; Generate a personalized excuse for avoiding conversation practice
(define-public (generate-excuse (category (string-ascii 30)) (urgency-level uint))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-avoidance-profiles caller) ERR-INVALID-USER))
    (daily-count (get daily-excuse-count user-data))
    (excuse-id (+ (get total-excuses-used user-data) u1))
    (rationalization-power (get rationalization-strength user-data))
  )
    (asserts! (< daily-count MAX-EXCUSES-PER-DAY) ERR-DAILY-LIMIT-EXCEEDED)
    (asserts! (<= urgency-level u5) ERR-INVALID-EXCUSE-TYPE)
    (let (
      (excuse-text (generate-contextual-excuse category urgency-level rationalization-power))
      (believability (* (+ urgency-level rationalization-power) u2))
    )
      (map-set excuse-library { category: category, excuse-id: excuse-id } {
        excuse-text: excuse-text,
        believability-score: believability,
        usage-count: u1,
        effectiveness-rating: (+ urgency-level u3),
        social-acceptance: (* urgency-level u15),
        guilt-mitigation: (* rationalization-power u3),
        created-block: stacks-block-height,
        creator: caller,
        validation-votes: u0,
        overuse-warning: (> daily-count u7)
      })
      (map-set user-avoidance-profiles caller (merge user-data {
        daily-excuse-count: (+ daily-count u1),
        total-excuses-used: excuse-id,
        last-excuse-block: stacks-block-height,
        avoidance-streak: (+ (get avoidance-streak user-data) u1)
      }))
      (var-set total-excuses-generated (+ (var-get total-excuses-generated) u1))
      (ok { excuse-id: excuse-id, excuse-text: excuse-text, believability: believability })
    )
  )
)

;; Validate and expand comfort zone (reluctantly)
(define-public (assess-comfort-zone (scenario (string-ascii 50)) (difficulty uint))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-avoidance-profiles caller) ERR-INVALID-USER))
    (comfort-zone (default-to {
      safe-topics: (list "weather" "food" "travel" "hobbies"),
      avoided-scenarios: (list "phone-calls" "job-interviews" "presentations" "debates"),
      acceptable-interaction-duration: u15,
      preferred-interaction-method: "text-based",
      maximum-group-size: u2,
      cultural-barriers: u6,
      accent-comprehension-comfort: u4,
      formal-vs-informal-preference: u3,
      topic-complexity-tolerance: u4,
      error-embarrassment-level: u9
    } (map-get? comfort-zone-metrics caller)))
  )
    (asserts! (and (>= difficulty u1) (<= difficulty EXPOSURE-DIFFICULTY-SCALE)) ERR-INVALID-DIFFICULTY)
    (let (
      (zone-expansion-needed (> difficulty (get topic-complexity-tolerance comfort-zone)))
      (anxiety-trigger (> difficulty u3))
      (excuse-needed (and zone-expansion-needed anxiety-trigger))
    )
      (if excuse-needed
        (match (generate-excuse "comfort-zone-protection" difficulty)
          success-response
          (ok { zone-expansion-needed: zone-expansion-needed, excuse-generated: true, excuse-details: (some success-response) })
          error-response
          (err error-response)
        )
        (ok { zone-expansion-needed: zone-expansion-needed, excuse-generated: false, excuse-details: none })
      )
    )
  )
)

;; Reluctantly attempt exposure therapy
(define-public (attempt-exposure-therapy (scenario (string-ascii 40)) (duration-minutes uint) (difficulty uint))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-avoidance-profiles caller) ERR-INVALID-USER))
    (attempt-id (+ (var-get total-exposure-attempts) u1))
    (anxiety-before (get social-anxiety-score user-data))
    (confidence-before (get confidence-level user-data))
  )
    (asserts! (<= difficulty EXPOSURE-DIFFICULTY-SCALE) ERR-INVALID-DIFFICULTY)
    (let (
      (success-probability (calculate-success-probability confidence-before difficulty anxiety-before))
      (random-outcome (mod stacks-block-height u100))
      (session-successful (< random-outcome success-probability))
      (anxiety-change (if session-successful (/ difficulty u2) difficulty))
      (anxiety-after (if session-successful (- anxiety-before anxiety-change) (+ anxiety-before anxiety-change)))
      (confidence-change (if session-successful BREAKTHROUGH-CONFIDENCE-BOOST (* AVOIDANCE-PENALTY u1)))
      (new-confidence (if session-successful (+ confidence-before confidence-change) (- confidence-before confidence-change)))
    )
      (map-set exposure-therapy-log { user: caller, attempt-id: attempt-id } {
        scenario-type: scenario,
        difficulty-level: difficulty,
        duration-seconds: (* duration-minutes u60),
        success-rating: (if session-successful u8 u3),
        anxiety-before: anxiety-before,
        anxiety-after: (if (< anxiety-after u10) anxiety-after u10),
        breakthrough-achieved: (and session-successful (> difficulty u3)),
        excuse-used-to-escape: (if session-successful none (some "sudden-technical-difficulties")),
        follow-up-avoidance-days: (if session-successful u0 (* difficulty u2)),
        confidence-gained: confidence-change,
        attempt-block: stacks-block-height
      })
      (map-set user-avoidance-profiles caller (merge user-data {
        confidence-level: (if (> new-confidence MAX-CONFIDENCE-LEVEL) MAX-CONFIDENCE-LEVEL (if (< new-confidence MIN-CONFIDENCE-LEVEL) MIN-CONFIDENCE-LEVEL new-confidence)),
        social-anxiety-score: (if (< anxiety-after u10) anxiety-after u10),
        last-conversation-attempt: stacks-block-height,
        avoidance-streak: (if session-successful u0 (+ (get avoidance-streak user-data) u1))
      }))
      (var-set total-exposure-attempts attempt-id)
      (ok { success: session-successful, confidence-change: confidence-change, anxiety-change: (if session-successful anxiety-change anxiety-change) })
    )
  )
)

;; Create advanced rationalization for app-based fluency delusion
(define-public (rationalize-app-fluency (app-hours uint) (real-conversation-minutes uint))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-avoidance-profiles caller) ERR-INVALID-USER))
    (fluency-ratio (if (> real-conversation-minutes u0) (/ app-hours real-conversation-minutes) u999))
    (delusion-strength (if (< (* fluency-ratio u2) u100) (* fluency-ratio u2) u100))
  )
    (let (
      (rationalization-text (if (> fluency-ratio u50)
        "App practice is more structured and comprehensive than random conversations"
        (if (> fluency-ratio u20)
          "I need to perfect my foundation before speaking with natives"
          "Real conversations are overrated - apps provide scientific learning")))
    )
      (map-set user-avoidance-profiles caller (merge user-data {
        app-fluency-delusion: delusion-strength,
        rationalization-strength: (+ (get rationalization-strength user-data) u2)
      }))
      (ok { rationalization: rationalization-text, delusion-strength: delusion-strength, fluency-ratio: fluency-ratio })
    )
  )
)

;; Track daily avoidance behaviors
(define-public (log-daily-avoidance (opportunities-avoided uint) (guilt-level uint))
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-avoidance-profiles caller) ERR-INVALID-USER))
    (log-date (/ stacks-block-height u144))
  )
    (map-set daily-avoidance-log { user: caller, log-date: log-date } {
      opportunities-avoided: opportunities-avoided,
      excuses-generated: (get daily-excuse-count user-data),
      comfort-zone-challenges: u0,
      rationalization-sessions: u1,
      confidence-fluctuation: (if (> (get confidence-level user-data) u5) (- (get confidence-level user-data) u5) u0),
      guilt-accumulation: guilt-level,
      progress-regression: opportunities-avoided,
      motivation-decay: (* opportunities-avoided u2)
    })
    (map-set user-avoidance-profiles caller (merge user-data {
      avoidance-streak: (+ (get avoidance-streak user-data) opportunities-avoided)
    }))
    (ok "Daily avoidance behaviors logged successfully")
  )
)

;; Generate therapeutic intervention when avoidance becomes excessive
(define-public (intervention-check)
  (let (
    (caller tx-sender)
    (user-data (unwrap! (map-get? user-avoidance-profiles caller) ERR-INVALID-USER))
    (avoidance-streak (get avoidance-streak user-data))
    (confidence-level (get confidence-level user-data))
  )
    (if (or (> avoidance-streak u30) (< confidence-level u3))
      (let (
        (intervention-message "Consider gradual exposure therapy to rebuild conversation confidence")
        (recommended-steps (list "Start with 5-minute text chats" "Practice with language exchange apps" "Join online speaking groups"))
      )
        (ok { intervention-needed: true, message: intervention-message, steps: recommended-steps })
      )
      (ok { intervention-needed: false, message: "Current avoidance levels within acceptable range", steps: (list) })
    )
  )
)

;; read only functions

;; Get user's avoidance profile
(define-read-only (get-avoidance-profile (user principal))
  (map-get? user-avoidance-profiles user)
)

;; Get excuse details from library
(define-read-only (get-excuse-details (category (string-ascii 30)) (excuse-id uint))
  (map-get? excuse-library { category: category, excuse-id: excuse-id })
)

;; Get comfort zone assessment
(define-read-only (get-comfort-zone-metrics (user principal))
  (map-get? comfort-zone-metrics user)
)

;; Calculate avoidance effectiveness score
(define-read-only (calculate-avoidance-effectiveness (user principal))
  (match (map-get? user-avoidance-profiles user)
    user-data
    (let (
      (excuse-success-rate (/ (get total-excuses-used user-data) (if (> (get avoidance-streak user-data) u1) (get avoidance-streak user-data) u1)))
      (comfort-zone-stability (* (get comfort-zone-size user-data) u2))
      (rationalization-power (get rationalization-strength user-data))
    )
      (some (/ (+ excuse-success-rate comfort-zone-stability rationalization-power) u3))
    )
    none
  )
)

;; Get platform avoidance statistics
(define-read-only (get-avoidance-platform-stats)
  {
    total-users: (var-get total-users),
    total-excuses-generated: (var-get total-excuses-generated),
    total-exposure-attempts: (var-get total-exposure-attempts),
    global-avoidance-rate: (var-get global-avoidance-rate),
    rationalization-effectiveness: (var-get rationalization-effectiveness)
  }
)

;; Check if user needs intervention
(define-read-only (check-intervention-urgency (user principal))
  (match (map-get? user-avoidance-profiles user)
    user-data
    (let (
      (avoidance-score (get avoidance-streak user-data))
      (confidence-crisis (< (get confidence-level user-data) u3))
      (excuse-dependency (> (get daily-excuse-count user-data) u8))
    )
      (some (or (> avoidance-score u50) (and confidence-crisis excuse-dependency)))
    )
    none
  )
)

;; private functions

;; Generate contextual excuse based on category and urgency
(define-private (generate-contextual-excuse (category (string-ascii 30)) (urgency uint) (rationalization-power uint))
  (if (is-eq category "technical-difficulties")
    "My internet connection has been unreliable for video calls lately"
    (if (is-eq category "scheduling-conflicts")
      "I have back-to-back meetings and can't commit to conversation time"
      (if (is-eq category "preparation-needed")
        "I want to review my vocabulary one more time before speaking"
        (if (is-eq category "cultural-barriers")
          "I don't want to accidentally say something culturally inappropriate"
          "I need to perfect my pronunciation before talking to native speakers"))))
)

;; Calculate success probability for exposure therapy
(define-private (calculate-success-probability (confidence uint) (difficulty uint) (anxiety uint))
  (let (
    (confidence-boost (* confidence u10))
    (difficulty-penalty (* difficulty u15))
    (anxiety-penalty (* anxiety u5))
    (base-success-rate u50)
  )
    (if (> (+ (- base-success-rate difficulty-penalty) (- confidence-boost anxiety-penalty)) u95) u95 (if (< (+ (- base-success-rate difficulty-penalty) (- confidence-boost anxiety-penalty)) u5) u5 (+ (- base-success-rate difficulty-penalty) (- confidence-boost anxiety-penalty))))
  )
)

;; Update global avoidance metrics
(define-private (update-global-avoidance-rate)
  (let (
    (total-users-count (var-get total-users))
    (total-excuses-count (var-get total-excuses-generated))
  )
    (if (> total-users-count u0)
      (let (
        (average-excuses-per-user (/ total-excuses-count total-users-count))
        (avoidance-rate (if (< (* average-excuses-per-user u5) u100) (* average-excuses-per-user u5) u100))
      )
        (var-set global-avoidance-rate avoidance-rate)
        avoidance-rate
      )
      u0
    )
  )
)

;; Calculate rationalization decay over time
(define-private (apply-rationalization-decay (user principal))
  (match (map-get? user-avoidance-profiles user)
    user-data
    (let (
      (blocks-since-last-excuse (- stacks-block-height (get last-excuse-block user-data)))
      (decay-amount (* (/ blocks-since-last-excuse u1000) RATIONALIZATION-DECAY-RATE))
      (new-strength (if (> (get rationalization-strength user-data) decay-amount)
        (- (get rationalization-strength user-data) decay-amount)
        u1))
    )
      (map-set user-avoidance-profiles user (merge user-data {
        rationalization-strength: new-strength
      }))
      true
    )
    false
  )
)

