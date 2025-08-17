;; Digital Therapeutics Treatment Protocol Contract
;; Manages digital therapeutic protocols, treatment plans, and dosing schedules

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-PROTOCOL-NOT-FOUND (err u201))
(define-constant ERR-PROTOCOL-EXISTS (err u202))
(define-constant ERR-INVALID-INPUT (err u203))
(define-constant ERR-PROTOCOL-INACTIVE (err u204))
(define-constant ERR-INVALID-DURATION (err u205))
(define-constant ERR-INVALID-VERSION (err u206))
(define-constant ERR-PROTOCOL-IN-USE (err u207))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Maximum values for validation
(define-constant MAX-PROTOCOL-NAME-LENGTH u100)
(define-constant MAX-DESCRIPTION-LENGTH u500)
(define-constant MAX-INTERVENTION-TYPE-LENGTH u50)
(define-constant MAX-DOSING-SCHEDULE-LENGTH u200)
(define-constant MAX-TARGET-OUTCOMES u5)
(define-constant MAX-OUTCOME-LENGTH u100)
(define-constant MAX-DURATION-WEEKS u104) ;; 2 years max
(define-constant MIN-DURATION-WEEKS u1)

;; Data variables
(define-data-var next-protocol-id uint u1)
(define-data-var total-protocols uint u0)
(define-data-var total-active-protocols uint u0)

;; Treatment protocol data structure
(define-map treatment-protocols
  { protocol-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    intervention-type: (string-ascii 50),
    dosing-schedule: (string-ascii 200),
    duration-weeks: uint,
    target-outcomes: (list 5 (string-ascii 100)),
    created-by: principal,
    version: uint,
    active: bool,
    created-at: uint,
    updated-at: uint,
    approved: bool,
    approved-by: (optional principal),
    approved-at: (optional uint)
  }
)

;; Protocol versioning - tracks all versions of a protocol
(define-map protocol-versions
  { protocol-id: uint, version: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    intervention-type: (string-ascii 50),
    dosing-schedule: (string-ascii 200),
    duration-weeks: uint,
    target-outcomes: (list 5 (string-ascii 100)),
    created-by: principal,
    created-at: uint,
    change-notes: (string-ascii 300)
  }
)

;; Protocol usage tracking
(define-map protocol-usage
  { protocol-id: uint }
  {
    total-assignments: uint,
    active-assignments: uint,
    completed-assignments: uint,
    success-rate: uint,
    last-used: (optional uint)
  }
)

;; Protocol categories for organization
(define-map protocol-categories
  { category: (string-ascii 50) }
  {
    description: (string-ascii 200),
    protocol-count: uint,
    created-at: uint
  }
)

;; Protocol to category mapping
(define-map protocol-category-mapping
  { protocol-id: uint }
  { category: (string-ascii 50) }
)

;; Authorized protocol creators (healthcare providers, researchers)
(define-map authorized-creators
  { creator: principal }
  {
    authorized: bool,
    role: (string-ascii 30),
    authorized-by: principal,
    authorized-at: uint
  }
)

;; Protocol effectiveness data
(define-map protocol-effectiveness
  { protocol-id: uint }
  {
    total-patients: uint,
    successful-completions: uint,
    average-adherence: uint,
    average-outcome-score: uint,
    last-updated: uint
  }
)

;; Read-only functions

;; Get protocol by ID
(define-read-only (get-protocol (protocol-id uint))
  (map-get? treatment-protocols { protocol-id: protocol-id })
)

;; Get protocol version
(define-read-only (get-protocol-version (protocol-id uint) (version uint))
  (map-get? protocol-versions { protocol-id: protocol-id, version: version })
)

;; Get protocol usage statistics
(define-read-only (get-protocol-usage (protocol-id uint))
  (map-get? protocol-usage { protocol-id: protocol-id })
)

;; Get protocol effectiveness data
(define-read-only (get-protocol-effectiveness (protocol-id uint))
  (map-get? protocol-effectiveness { protocol-id: protocol-id })
)

;; Check if creator is authorized
(define-read-only (is-authorized-creator (creator principal))
  (match (map-get? authorized-creators { creator: creator })
    auth-data (get authorized auth-data)
    false
  )
)

;; Get total number of protocols
(define-read-only (get-total-protocols)
  (var-get total-protocols)
)

;; Get total active protocols
(define-read-only (get-total-active-protocols)
  (var-get total-active-protocols)
)

;; Get protocol category
(define-read-only (get-protocol-category (protocol-id uint))
  (map-get? protocol-category-mapping { protocol-id: protocol-id })
)

;; Get category information
(define-read-only (get-category-info (category (string-ascii 50)))
  (map-get? protocol-categories { category: category })
)

;; Private functions

;; Validate protocol name
(define-private (is-valid-protocol-name (name (string-ascii 100)))
  (and
    (> (len name) u0)
    (<= (len name) MAX-PROTOCOL-NAME-LENGTH)
  )
)

;; Validate description
(define-private (is-valid-description (description (string-ascii 500)))
  (and
    (> (len description) u0)
    (<= (len description) MAX-DESCRIPTION-LENGTH)
  )
)

;; Validate intervention type
(define-private (is-valid-intervention-type (intervention-type (string-ascii 50)))
  (and
    (> (len intervention-type) u0)
    (<= (len intervention-type) MAX-INTERVENTION-TYPE-LENGTH)
  )
)

;; Validate dosing schedule
(define-private (is-valid-dosing-schedule (dosing-schedule (string-ascii 200)))
  (and
    (> (len dosing-schedule) u0)
    (<= (len dosing-schedule) MAX-DOSING-SCHEDULE-LENGTH)
  )
)

;; Validate duration
(define-private (is-valid-duration (duration-weeks uint))
  (and
    (>= duration-weeks MIN-DURATION-WEEKS)
    (<= duration-weeks MAX-DURATION-WEEKS)
  )
)

;; Validate target outcomes list
(define-private (is-valid-target-outcomes (outcomes (list 5 (string-ascii 100))))
  (and
    (> (len outcomes) u0)
    (<= (len outcomes) MAX-TARGET-OUTCOMES)
  )
)

;; Initialize protocol usage tracking
(define-private (initialize-protocol-usage (protocol-id uint))
  (map-set protocol-usage
    { protocol-id: protocol-id }
    {
      total-assignments: u0,
      active-assignments: u0,
      completed-assignments: u0,
      success-rate: u0,
      last-used: none
    }
  )
)

;; Initialize protocol effectiveness tracking
(define-private (initialize-protocol-effectiveness (protocol-id uint))
  (map-set protocol-effectiveness
    { protocol-id: protocol-id }
    {
      total-patients: u0,
      successful-completions: u0,
      average-adherence: u0,
      average-outcome-score: u0,
      last-updated: block-height
    }
  )
)

;; Public functions

;; Authorize a protocol creator
(define-public (authorize-creator
  (creator principal)
  (role (string-ascii 30))
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len role) u0) ERR-INVALID-INPUT)

    (map-set authorized-creators
      { creator: creator }
      {
        authorized: true,
        role: role,
        authorized-by: tx-sender,
        authorized-at: block-height
      }
    )
    (ok true)
  )
)

;; Revoke creator authorization
(define-public (revoke-creator-authorization (creator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set authorized-creators
      { creator: creator }
      {
        authorized: false,
        role: "revoked",
        authorized-by: tx-sender,
        authorized-at: block-height
      }
    )
    (ok true)
  )
)

;; Create a new protocol category
(define-public (create-protocol-category
  (category (string-ascii 50))
  (description (string-ascii 200))
)
  (begin
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-authorized-creator tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len category) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? protocol-categories { category: category })) ERR-PROTOCOL-EXISTS)

    (map-set protocol-categories
      { category: category }
      {
        description: description,
        protocol-count: u0,
        created-at: block-height
      }
    )
    (ok true)
  )
)

;; Create a new treatment protocol
(define-public (create-protocol
  (name (string-ascii 100))
  (description (string-ascii 500))
  (intervention-type (string-ascii 50))
  (dosing-schedule (string-ascii 200))
  (duration-weeks uint)
  (target-outcomes (list 5 (string-ascii 100)))
  (category (string-ascii 50))
)
  (let
    (
      (protocol-id (var-get next-protocol-id))
      (current-time block-height)
    )
    ;; Validate authorization
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-authorized-creator tx-sender)) ERR-NOT-AUTHORIZED)

    ;; Validate inputs
    (asserts! (is-valid-protocol-name name) ERR-INVALID-INPUT)
    (asserts! (is-valid-description description) ERR-INVALID-INPUT)
    (asserts! (is-valid-intervention-type intervention-type) ERR-INVALID-INPUT)
    (asserts! (is-valid-dosing-schedule dosing-schedule) ERR-INVALID-INPUT)
    (asserts! (is-valid-duration duration-weeks) ERR-INVALID-DURATION)
    (asserts! (is-valid-target-outcomes target-outcomes) ERR-INVALID-INPUT)

    ;; Validate category exists
    (asserts! (is-some (map-get? protocol-categories { category: category })) ERR-INVALID-INPUT)

    ;; Create protocol record
    (map-set treatment-protocols
      { protocol-id: protocol-id }
      {
        name: name,
        description: description,
        intervention-type: intervention-type,
        dosing-schedule: dosing-schedule,
        duration-weeks: duration-weeks,
        target-outcomes: target-outcomes,
        created-by: tx-sender,
        version: u1,
        active: true,
        created-at: current-time,
        updated-at: current-time,
        approved: false,
        approved-by: none,
        approved-at: none
      }
    )

    ;; Create initial version record
    (map-set protocol-versions
      { protocol-id: protocol-id, version: u1 }
      {
        name: name,
        description: description,
        intervention-type: intervention-type,
        dosing-schedule: dosing-schedule,
        duration-weeks: duration-weeks,
        target-outcomes: target-outcomes,
        created-by: tx-sender,
        created-at: current-time,
        change-notes: "Initial protocol creation"
      }
    )

    ;; Set protocol category
    (map-set protocol-category-mapping
      { protocol-id: protocol-id }
      { category: category }
    )

    ;; Update category count
    (map-set protocol-categories
      { category: category }
      (merge
        (unwrap-panic (map-get? protocol-categories { category: category }))
        { protocol-count: (+ (get protocol-count (unwrap-panic (map-get? protocol-categories { category: category }))) u1) }
      )
    )

    ;; Initialize tracking
    (initialize-protocol-usage protocol-id)
    (initialize-protocol-effectiveness protocol-id)

    ;; Update counters
    (var-set next-protocol-id (+ protocol-id u1))
    (var-set total-protocols (+ (var-get total-protocols) u1))
    (var-set total-active-protocols (+ (var-get total-active-protocols) u1))

    (ok protocol-id)
  )
)

;; Update an existing protocol (creates new version)
(define-public (update-protocol
  (protocol-id uint)
  (name (string-ascii 100))
  (description (string-ascii 500))
  (intervention-type (string-ascii 50))
  (dosing-schedule (string-ascii 200))
  (duration-weeks uint)
  (target-outcomes (list 5 (string-ascii 100)))
  (change-notes (string-ascii 300))
)
  (let
    (
      (protocol-data (unwrap! (map-get? treatment-protocols { protocol-id: protocol-id }) ERR-PROTOCOL-NOT-FOUND))
      (new-version (+ (get version protocol-data) u1))
      (current-time block-height)
    )
    ;; Validate authorization (only creator or contract owner)
    (asserts!
      (or
        (is-eq tx-sender (get created-by protocol-data))
        (is-eq tx-sender CONTRACT-OWNER)
      )
      ERR-NOT-AUTHORIZED
    )

    ;; Validate protocol is active
    (asserts! (get active protocol-data) ERR-PROTOCOL-INACTIVE)

    ;; Validate inputs
    (asserts! (is-valid-protocol-name name) ERR-INVALID-INPUT)
    (asserts! (is-valid-description description) ERR-INVALID-INPUT)
    (asserts! (is-valid-intervention-type intervention-type) ERR-INVALID-INPUT)
    (asserts! (is-valid-dosing-schedule dosing-schedule) ERR-INVALID-INPUT)
    (asserts! (is-valid-duration duration-weeks) ERR-INVALID-DURATION)
    (asserts! (is-valid-target-outcomes target-outcomes) ERR-INVALID-INPUT)
    (asserts! (> (len change-notes) u0) ERR-INVALID-INPUT)

    ;; Update main protocol record
    (map-set treatment-protocols
      { protocol-id: protocol-id }
      (merge protocol-data
        {
          name: name,
          description: description,
          intervention-type: intervention-type,
          dosing-schedule: dosing-schedule,
          duration-weeks: duration-weeks,
          target-outcomes: target-outcomes,
          version: new-version,
          updated-at: current-time,
          approved: false,
          approved-by: none,
          approved-at: none
        }
      )
    )

    ;; Create new version record
    (map-set protocol-versions
      { protocol-id: protocol-id, version: new-version }
      {
        name: name,
        description: description,
        intervention-type: intervention-type,
        dosing-schedule: dosing-schedule,
        duration-weeks: duration-weeks,
        target-outcomes: target-outcomes,
        created-by: tx-sender,
        created-at: current-time,
        change-notes: change-notes
      }
    )

    (ok new-version)
  )
)

;; Approve a protocol (only contract owner or authorized approvers)
(define-public (approve-protocol (protocol-id uint))
  (let
    (
      (protocol-data (unwrap! (map-get? treatment-protocols { protocol-id: protocol-id }) ERR-PROTOCOL-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (get active protocol-data) ERR-PROTOCOL-INACTIVE)
    (asserts! (not (get approved protocol-data)) ERR-INVALID-INPUT)

    (map-set treatment-protocols
      { protocol-id: protocol-id }
      (merge protocol-data
        {
          approved: true,
          approved-by: (some tx-sender),
          approved-at: (some block-height),
          updated-at: block-height
        }
      )
    )
    (ok true)
  )
)

;; Deactivate a protocol
(define-public (deactivate-protocol (protocol-id uint))
  (let
    (
      (protocol-data (unwrap! (map-get? treatment-protocols { protocol-id: protocol-id }) ERR-PROTOCOL-NOT-FOUND))
      (usage-data (unwrap! (map-get? protocol-usage { protocol-id: protocol-id }) ERR-PROTOCOL-NOT-FOUND))
    )
    ;; Only creator or contract owner can deactivate
    (asserts!
      (or
        (is-eq tx-sender (get created-by protocol-data))
        (is-eq tx-sender CONTRACT-OWNER)
      )
      ERR-NOT-AUTHORIZED
    )

    (asserts! (get active protocol-data) ERR-PROTOCOL-INACTIVE)

    ;; Check if protocol is currently in use
    (asserts! (is-eq (get active-assignments usage-data) u0) ERR-PROTOCOL-IN-USE)

    (map-set treatment-protocols
      { protocol-id: protocol-id }
      (merge protocol-data
        {
          active: false,
          updated-at: block-height
        }
      )
    )

    ;; Update active protocols counter
    (var-set total-active-protocols (- (var-get total-active-protocols) u1))

    (ok true)
  )
)

;; Update protocol usage statistics (called by compliance tracking contract)
(define-public (update-protocol-usage
  (protocol-id uint)
  (assignment-change int)
  (active-change int)
  (completed-change int)
)
  (let
    (
      (usage-data (unwrap! (map-get? protocol-usage { protocol-id: protocol-id }) ERR-PROTOCOL-NOT-FOUND))
      (new-total (+ (get total-assignments usage-data) (if (> assignment-change 0) (to-uint assignment-change) u0)))
      (new-active (+ (get active-assignments usage-data) (if (> active-change 0) (to-uint active-change) u0)))
      (new-completed (+ (get completed-assignments usage-data) (if (> completed-change 0) (to-uint completed-change) u0)))
    )
    ;; This function should be called by authorized contracts only
    ;; For now, allowing any caller - in production, implement proper authorization

    (map-set protocol-usage
      { protocol-id: protocol-id }
      {
        total-assignments: new-total,
        active-assignments: new-active,
        completed-assignments: new-completed,
        success-rate: (if (> new-total u0) (/ (* new-completed u100) new-total) u0),
        last-used: (some block-height)
      }
    )
    (ok true)
  )
)

;; Update protocol effectiveness data
(define-public (update-protocol-effectiveness
  (protocol-id uint)
  (patient-count-change uint)
  (successful-completions-change uint)
  (new-average-adherence uint)
  (new-average-outcome-score uint)
)
  (let
    (
      (effectiveness-data (unwrap! (map-get? protocol-effectiveness { protocol-id: protocol-id }) ERR-PROTOCOL-NOT-FOUND))
    )
    ;; Validate adherence and outcome scores are percentages (0-100)
    (asserts! (<= new-average-adherence u100) ERR-INVALID-INPUT)
    (asserts! (<= new-average-outcome-score u100) ERR-INVALID-INPUT)

    (map-set protocol-effectiveness
      { protocol-id: protocol-id }
      {
        total-patients: (+ (get total-patients effectiveness-data) patient-count-change),
        successful-completions: (+ (get successful-completions effectiveness-data) successful-completions-change),
        average-adherence: new-average-adherence,
        average-outcome-score: new-average-outcome-score,
        last-updated: block-height
      }
    )
    (ok true)
  )
)
