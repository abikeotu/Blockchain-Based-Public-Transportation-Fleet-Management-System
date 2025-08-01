;; Bus Maintenance Scheduling Contract
;; Predicts vehicle maintenance needs to prevent breakdowns and service disruptions

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-VEHICLE-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-MAINTENANCE-ALREADY-SCHEDULED (err u103))
(define-constant ERR-MAINTENANCE-NOT-FOUND (err u104))

;; Data Variables
(define-data-var next-vehicle-id uint u1)
(define-data-var next-maintenance-id uint u1)

;; Data Maps
(define-map vehicles
  { vehicle-id: uint }
  {
    vehicle-number: (string-ascii 20),
    vehicle-type: (string-ascii 10),
    manufacture-year: uint,
    current-mileage: uint,
    last-maintenance-date: uint,
    maintenance-interval: uint,
    is-active: bool,
    fleet-manager: principal
  }
)

(define-map maintenance-schedules
  { maintenance-id: uint }
  {
    vehicle-id: uint,
    scheduled-date: uint,
    maintenance-type: (string-ascii 50),
    estimated-cost: uint,
    assigned-crew: principal,
    status: (string-ascii 20),
    priority: uint
  }
)

(define-map maintenance-history
  { vehicle-id: uint, maintenance-date: uint }
  {
    maintenance-type: (string-ascii 50),
    actual-cost: uint,
    crew-assigned: principal,
    parts-replaced: (string-ascii 200),
    next-service-mileage: uint
  }
)

;; Authorization Functions
(define-private (is-authorized (caller principal))
  (or (is-eq caller CONTRACT-OWNER)
      (is-some (map-get? vehicles { vehicle-id: u1 }))))

;; Vehicle Management Functions
(define-public (register-vehicle
  (vehicle-number (string-ascii 20))
  (vehicle-type (string-ascii 10))
  (manufacture-year uint)
  (maintenance-interval uint))
  (let ((vehicle-id (var-get next-vehicle-id)))
    (asserts! (> (len vehicle-number) u0) ERR-INVALID-INPUT)
    (asserts! (> manufacture-year u1990) ERR-INVALID-INPUT)
    (asserts! (> maintenance-interval u0) ERR-INVALID-INPUT)

    (map-set vehicles
      { vehicle-id: vehicle-id }
      {
        vehicle-number: vehicle-number,
        vehicle-type: vehicle-type,
        manufacture-year: manufacture-year,
        current-mileage: u0,
        last-maintenance-date: u0,
        maintenance-interval: maintenance-interval,
        is-active: true,
        fleet-manager: tx-sender
      })

    (var-set next-vehicle-id (+ vehicle-id u1))
    (ok vehicle-id)))

(define-public (update-vehicle-mileage (vehicle-id uint) (new-mileage uint))
  (let ((vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) ERR-VEHICLE-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (>= new-mileage (get current-mileage vehicle)) ERR-INVALID-INPUT)

    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { current-mileage: new-mileage }))

    (ok true)))

;; Maintenance Scheduling Functions
(define-public (schedule-maintenance
  (vehicle-id uint)
  (scheduled-date uint)
  (maintenance-type (string-ascii 50))
  (estimated-cost uint)
  (assigned-crew principal)
  (priority uint))
  (let ((maintenance-id (var-get next-maintenance-id))
        (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) ERR-VEHICLE-NOT-FOUND)))

    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> scheduled-date block-height) ERR-INVALID-INPUT)
    (asserts! (> (len maintenance-type) u0) ERR-INVALID-INPUT)
    (asserts! (<= priority u5) ERR-INVALID-INPUT)

    (map-set maintenance-schedules
      { maintenance-id: maintenance-id }
      {
        vehicle-id: vehicle-id,
        scheduled-date: scheduled-date,
        maintenance-type: maintenance-type,
        estimated-cost: estimated-cost,
        assigned-crew: assigned-crew,
        status: "scheduled",
        priority: priority
      })

    (var-set next-maintenance-id (+ maintenance-id u1))
    (ok maintenance-id)))

(define-public (complete-maintenance
  (maintenance-id uint)
  (actual-cost uint)
  (parts-replaced (string-ascii 200))
  (next-service-mileage uint))
  (let ((maintenance (unwrap! (map-get? maintenance-schedules { maintenance-id: maintenance-id }) ERR-MAINTENANCE-NOT-FOUND))
        (vehicle-id (get vehicle-id maintenance)))

    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status maintenance) "scheduled") ERR-INVALID-INPUT)

    ;; Update maintenance schedule status
    (map-set maintenance-schedules
      { maintenance-id: maintenance-id }
      (merge maintenance { status: "completed" }))

    ;; Record maintenance history
    (map-set maintenance-history
      { vehicle-id: vehicle-id, maintenance-date: block-height }
      {
        maintenance-type: (get maintenance-type maintenance),
        actual-cost: actual-cost,
        crew-assigned: (get assigned-crew maintenance),
        parts-replaced: parts-replaced,
        next-service-mileage: next-service-mileage
      })

    ;; Update vehicle last maintenance date
    (let ((vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) ERR-VEHICLE-NOT-FOUND)))
      (map-set vehicles
        { vehicle-id: vehicle-id }
        (merge vehicle { last-maintenance-date: block-height })))

    (ok true)))

;; Predictive Maintenance Functions
(define-read-only (predict-maintenance-need (vehicle-id uint))
  (let ((vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) ERR-VEHICLE-NOT-FOUND)))
    (let ((current-mileage (get current-mileage vehicle))
          (last-maintenance (get last-maintenance-date vehicle))
          (maintenance-interval (get maintenance-interval vehicle))
          (blocks-since-maintenance (- block-height last-maintenance)))

      ;; Simple prediction based on mileage and time
      (if (or (> blocks-since-maintenance (* maintenance-interval u144)) ;; ~1 day = 144 blocks
              (> (mod current-mileage u10000) u8000)) ;; High mileage threshold
        (ok { needs-maintenance: true, urgency: u3, recommended-date: (+ block-height u1440) })
        (ok { needs-maintenance: false, urgency: u1, recommended-date: (+ block-height u4320) })))))

;; Query Functions
(define-read-only (get-vehicle (vehicle-id uint))
  (map-get? vehicles { vehicle-id: vehicle-id }))

(define-read-only (get-maintenance-schedule (maintenance-id uint))
  (map-get? maintenance-schedules { maintenance-id: maintenance-id }))

(define-read-only (get-maintenance-history (vehicle-id uint) (maintenance-date uint))
  (map-get? maintenance-history { vehicle-id: vehicle-id, maintenance-date: maintenance-date }))

(define-read-only (get-vehicle-count)
  (- (var-get next-vehicle-id) u1))
