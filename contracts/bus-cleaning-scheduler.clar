;; Bus Cleaning Scheduler - Transit Fleet Deep Cleaning Management
;; Manages cleaning schedules, crew coordination, completion tracking, and inspection verification

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-schedule-not-found (err u101))
(define-constant err-invalid-status (err u102))
(define-constant err-crew-not-assigned (err u103))
(define-constant err-not-completed (err u104))
(define-constant err-inspection-not-found (err u105))
(define-constant err-already-exists (err u106))

;; Data Variables
(define-data-var schedule-id-nonce uint u0)
(define-data-var crew-assignment-id-nonce uint u0)
(define-data-var completion-id-nonce uint u0)
(define-data-var inspection-id-nonce uint u0)

;; Data Maps
(define-map cleaning-schedules
  { schedule-id: uint }
  {
    bus-id: (string-ascii 50),
    scheduled-date: uint,
    scheduled-time: uint,
    cleaning-type: (string-ascii 50),
    status: (string-ascii 20),
    created-by: principal,
    created-at: uint,
    updated-at: uint
  }
)

(define-map crew-assignments
  { assignment-id: uint }
  {
    schedule-id: uint,
    crew-lead: principal,
    crew-size: uint,
    check-in-time: uint,
    checked-in: bool,
    assigned-by: principal,
    assigned-at: uint
  }
)

(define-map cleaning-completions
  { completion-id: uint }
  {
    schedule-id: uint,
    completed-by: principal,
    completion-time: uint,
    tasks-completed: (string-ascii 500),
    materials-used: (string-ascii 300),
    duration-minutes: uint,
    notes: (string-ascii 500)
  }
)

(define-map inspections
  { inspection-id: uint }
  {
    schedule-id: uint,
    inspector: principal,
    inspection-time: uint,
    passed: bool,
    score: uint,
    findings: (string-ascii 500),
    requires-reinspection: bool
  }
)

(define-map compliance-records
  { schedule-id: uint }
  {
    standard-met: bool,
    disinfectant-type: (string-ascii 100),
    disinfectant-concentration: uint,
    temperature: uint,
    humidity: uint,
    documented-by: principal,
    documented-at: uint
  }
)

;; Private Functions
(define-private (is-authorized (caller principal))
  (or (is-eq caller contract-owner) (is-eq caller tx-sender))
)

;; Public Functions - Schedule Management
(define-public (create-cleaning-schedule
  (bus-id (string-ascii 50))
  (scheduled-date uint)
  (scheduled-time uint)
  (cleaning-type (string-ascii 50)))
  (let
    (
      (new-schedule-id (+ (var-get schedule-id-nonce) u1))
    )
    (map-set cleaning-schedules
      { schedule-id: new-schedule-id }
      {
        bus-id: bus-id,
        scheduled-date: scheduled-date,
        scheduled-time: scheduled-time,
        cleaning-type: cleaning-type,
        status: "scheduled",
        created-by: tx-sender,
        created-at: block-height,
        updated-at: block-height
      }
    )
    (var-set schedule-id-nonce new-schedule-id)
    (ok new-schedule-id)
  )
)

(define-public (update-schedule-status (schedule-id uint) (new-status (string-ascii 20)))
  (let
    (
      (schedule (unwrap! (map-get? cleaning-schedules { schedule-id: schedule-id }) err-schedule-not-found))
    )
    (asserts! (is-authorized tx-sender) err-not-authorized)
    (map-set cleaning-schedules
      { schedule-id: schedule-id }
      (merge schedule { status: new-status, updated-at: block-height })
    )
    (ok true)
  )
)

;; Crew Assignment and Check-in
(define-public (assign-crew
  (schedule-id uint)
  (crew-lead principal)
  (crew-size uint))
  (let
    (
      (new-assignment-id (+ (var-get crew-assignment-id-nonce) u1))
      (schedule (unwrap! (map-get? cleaning-schedules { schedule-id: schedule-id }) err-schedule-not-found))
    )
    (map-set crew-assignments
      { assignment-id: new-assignment-id }
      {
        schedule-id: schedule-id,
        crew-lead: crew-lead,
        crew-size: crew-size,
        check-in-time: u0,
        checked-in: false,
        assigned-by: tx-sender,
        assigned-at: block-height
      }
    )
    (var-set crew-assignment-id-nonce new-assignment-id)
    (ok new-assignment-id)
  )
)

(define-public (crew-check-in (assignment-id uint))
  (let
    (
      (assignment (unwrap! (map-get? crew-assignments { assignment-id: assignment-id }) err-crew-not-assigned))
    )
    (asserts! (is-eq tx-sender (get crew-lead assignment)) err-not-authorized)
    (map-set crew-assignments
      { assignment-id: assignment-id }
      (merge assignment {
        check-in-time: block-height,
        checked-in: true
      })
    )
    (ok true)
  )
)

;; Completion Tracking
(define-public (complete-cleaning
  (schedule-id uint)
  (tasks-completed (string-ascii 500))
  (materials-used (string-ascii 300))
  (duration-minutes uint)
  (notes (string-ascii 500)))
  (let
    (
      (new-completion-id (+ (var-get completion-id-nonce) u1))
      (schedule (unwrap! (map-get? cleaning-schedules { schedule-id: schedule-id }) err-schedule-not-found))
    )
    (map-set cleaning-completions
      { completion-id: new-completion-id }
      {
        schedule-id: schedule-id,
        completed-by: tx-sender,
        completion-time: block-height,
        tasks-completed: tasks-completed,
        materials-used: materials-used,
        duration-minutes: duration-minutes,
        notes: notes
      }
    )
    (var-set completion-id-nonce new-completion-id)
    (try! (update-schedule-status schedule-id "completed"))
    (ok new-completion-id)
  )
)

;; Inspection System
(define-public (assign-inspector (schedule-id uint) (inspector principal))
  (let
    (
      (schedule (unwrap! (map-get? cleaning-schedules { schedule-id: schedule-id }) err-schedule-not-found))
    )
    (asserts! (is-authorized tx-sender) err-not-authorized)
    (asserts! (is-eq (get status schedule) "completed") err-not-completed)
    (ok true)
  )
)

(define-public (record-inspection
  (schedule-id uint)
  (passed bool)
  (score uint)
  (findings (string-ascii 500))
  (requires-reinspection bool))
  (let
    (
      (new-inspection-id (+ (var-get inspection-id-nonce) u1))
      (schedule (unwrap! (map-get? cleaning-schedules { schedule-id: schedule-id }) err-schedule-not-found))
    )
    (map-set inspections
      { inspection-id: new-inspection-id }
      {
        schedule-id: schedule-id,
        inspector: tx-sender,
        inspection-time: block-height,
        passed: passed,
        score: score,
        findings: findings,
        requires-reinspection: requires-reinspection
      }
    )
    (var-set inspection-id-nonce new-inspection-id)
    (try! (update-schedule-status schedule-id (if passed "inspected-pass" "inspected-fail")))
    (ok new-inspection-id)
  )
)

;; Compliance Documentation
(define-public (document-compliance
  (schedule-id uint)
  (standard-met bool)
  (disinfectant-type (string-ascii 100))
  (disinfectant-concentration uint)
  (temperature uint)
  (humidity uint))
  (let
    (
      (schedule (unwrap! (map-get? cleaning-schedules { schedule-id: schedule-id }) err-schedule-not-found))
    )
    (map-set compliance-records
      { schedule-id: schedule-id }
      {
        standard-met: standard-met,
        disinfectant-type: disinfectant-type,
        disinfectant-concentration: disinfectant-concentration,
        temperature: temperature,
        humidity: humidity,
        documented-by: tx-sender,
        documented-at: block-height
      }
    )
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-schedule-details (schedule-id uint))
  (ok (map-get? cleaning-schedules { schedule-id: schedule-id }))
)

(define-read-only (get-crew-assignment (assignment-id uint))
  (ok (map-get? crew-assignments { assignment-id: assignment-id }))
)

(define-read-only (get-completion-record (completion-id uint))
  (ok (map-get? cleaning-completions { completion-id: completion-id }))
)

(define-read-only (get-inspection-results (inspection-id uint))
  (ok (map-get? inspections { inspection-id: inspection-id }))
)

(define-read-only (get-compliance-status (schedule-id uint))
  (ok (map-get? compliance-records { schedule-id: schedule-id }))
)

(define-read-only (get-current-schedule-id)
  (ok (var-get schedule-id-nonce))
)

(define-read-only (get-current-inspection-id)
  (ok (var-get inspection-id-nonce))
)


;; title: bus-cleaning-scheduler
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

