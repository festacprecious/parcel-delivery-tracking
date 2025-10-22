;; title: parcel-tracker
;; version: 1.0.0
;; summary: Parcel delivery tracking system with routing optimization and customer notifications
;; description: Manages parcel registration, status updates, delivery confirmation, and automated notifications

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-already-delivered (err u105))
(define-constant err-invalid-tracking (err u106))

;; Status constants
(define-constant status-registered u1)
(define-constant status-in-transit u2)
(define-constant status-out-for-delivery u3)
(define-constant status-delivered u4)
(define-constant status-failed-delivery u5)
(define-constant status-returned u6)

;; Data Variables
(define-data-var parcel-counter uint u0)

;; Data Maps
(define-map parcels
    { tracking-id: (string-ascii 50) }
    {
        sender: principal,
        recipient: principal,
        origin: (string-utf8 200),
        destination: (string-utf8 200),
        status: uint,
        registered-at: uint,
        delivered-at: (optional uint),
        current-location: (string-utf8 200),
        weight: uint,
        signature: (optional (string-ascii 100))
    }
)

(define-map tracking-history
    { tracking-id: (string-ascii 50), event-id: uint }
    {
        status: uint,
        location: (string-utf8 200),
        timestamp: uint,
        notes: (string-utf8 500),
        updated-by: principal
    }
)

(define-map event-counters
    { tracking-id: (string-ascii 50) }
    { count: uint }
)

(define-map authorized-workers
    { worker: principal }
    { authorized: bool, added-at: uint }
)

(define-map delivery-routes
    { tracking-id: (string-ascii 50) }
    {
        waypoints: (list 10 (string-utf8 200)),
        current-waypoint: uint,
        estimated-delivery: uint
    }
)

(define-map customer-notifications
    { tracking-id: (string-ascii 50), notification-id: uint }
    {
        message: (string-utf8 500),
        sent-at: uint,
        notification-type: (string-ascii 50)
    }
)

;; Private Functions
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-worker (worker principal))
    (default-to false (get authorized (map-get? authorized-workers { worker: worker })))
)

(define-private (get-event-count (tracking-id (string-ascii 50)))
    (default-to u0 (get count (map-get? event-counters { tracking-id: tracking-id })))
)

(define-private (increment-event-count (tracking-id (string-ascii 50)))
    (let ((current-count (get-event-count tracking-id)))
        (map-set event-counters
            { tracking-id: tracking-id }
            { count: (+ current-count u1) }
        )
        (+ current-count u1)
    )
)

(define-private (add-tracking-event 
    (tracking-id (string-ascii 50))
    (status-code uint)
    (location (string-utf8 200))
    (notes (string-utf8 500)))
    (let ((event-id (increment-event-count tracking-id)))
        (map-set tracking-history
            { tracking-id: tracking-id, event-id: event-id }
            {
                status: status-code,
                location: location,
                timestamp: block-height,
                notes: notes,
                updated-by: tx-sender
            }
        )
        (ok event-id)
    )
)

;; Public Functions
(define-public (register-parcel
    (tracking-id (string-ascii 50))
    (recipient principal)
    (origin (string-utf8 200))
    (destination (string-utf8 200))
    (weight uint))
    (begin
        (asserts! (is-authorized-worker tx-sender) err-unauthorized)
        (asserts! (is-none (map-get? parcels { tracking-id: tracking-id })) err-already-exists)
        (map-set parcels
            { tracking-id: tracking-id }
            {
                sender: tx-sender,
                recipient: recipient,
                origin: origin,
                destination: destination,
                status: status-registered,
                registered-at: block-height,
                delivered-at: none,
                current-location: origin,
                weight: weight,
                signature: none
            }
        )
        (map-set event-counters { tracking-id: tracking-id } { count: u0 })
        (unwrap-panic (add-tracking-event tracking-id status-registered origin u"Parcel registered in system"))
        (var-set parcel-counter (+ (var-get parcel-counter) u1))
        (ok true)
    )
)

(define-public (update-status
    (tracking-id (string-ascii 50))
    (new-status uint)
    (location (string-utf8 200))
    (notes (string-utf8 500)))
    (let ((parcel (unwrap! (map-get? parcels { tracking-id: tracking-id }) err-not-found)))
        (asserts! (is-authorized-worker tx-sender) err-unauthorized)
        (asserts! (<= new-status status-returned) err-invalid-status)
        (asserts! (not (is-eq (get status parcel) status-delivered)) err-already-delivered)
        (map-set parcels
            { tracking-id: tracking-id }
            (merge parcel { status: new-status, current-location: location })
        )
        (unwrap-panic (add-tracking-event tracking-id new-status location notes))
        (ok true)
    )
)

(define-public (confirm-delivery
    (tracking-id (string-ascii 50))
    (signature (string-ascii 100)))
    (let ((parcel (unwrap! (map-get? parcels { tracking-id: tracking-id }) err-not-found)))
        (asserts! (is-authorized-worker tx-sender) err-unauthorized)
        (asserts! (not (is-eq (get status parcel) status-delivered)) err-already-delivered)
        (map-set parcels
            { tracking-id: tracking-id }
            (merge parcel {
                status: status-delivered,
                delivered-at: (some block-height),
                signature: (some signature)
            })
        )
        (unwrap-panic (add-tracking-event tracking-id status-delivered (get destination parcel) u"Parcel delivered successfully"))
        (ok true)
    )
)

(define-public (update-route
    (tracking-id (string-ascii 50))
    (waypoints (list 10 (string-utf8 200)))
    (estimated-delivery uint))
    (begin
        (asserts! (is-authorized-worker tx-sender) err-unauthorized)
        (asserts! (is-some (map-get? parcels { tracking-id: tracking-id })) err-not-found)
        (map-set delivery-routes
            { tracking-id: tracking-id }
            {
                waypoints: waypoints,
                current-waypoint: u0,
                estimated-delivery: estimated-delivery
            }
        )
        (ok true)
    )
)

(define-public (add-notification
    (tracking-id (string-ascii 50))
    (message (string-utf8 500))
    (notification-type (string-ascii 50)))
    (let ((notification-id (get-event-count tracking-id)))
        (asserts! (is-authorized-worker tx-sender) err-unauthorized)
        (asserts! (is-some (map-get? parcels { tracking-id: tracking-id })) err-not-found)
        (map-set customer-notifications
            { tracking-id: tracking-id, notification-id: notification-id }
            {
                message: message,
                sent-at: block-height,
                notification-type: notification-type
            }
        )
        (ok notification-id)
    )
)

(define-public (authorize-worker (worker principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (map-set authorized-workers
            { worker: worker }
            { authorized: true, added-at: block-height }
        )
        (ok true)
    )
)

(define-public (revoke-worker (worker principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (map-set authorized-workers
            { worker: worker }
            { authorized: false, added-at: block-height }
        )
        (ok true)
    )
)

;; Read-Only Functions
(define-read-only (get-parcel-info (tracking-id (string-ascii 50)))
    (ok (unwrap! (map-get? parcels { tracking-id: tracking-id }) err-not-found))
)

(define-read-only (get-parcel-status (tracking-id (string-ascii 50)))
    (ok (get status (unwrap! (map-get? parcels { tracking-id: tracking-id }) err-not-found)))
)

(define-read-only (get-tracking-event
    (tracking-id (string-ascii 50))
    (event-id uint))
    (ok (unwrap! (map-get? tracking-history { tracking-id: tracking-id, event-id: event-id }) err-not-found))
)

(define-read-only (get-delivery-route (tracking-id (string-ascii 50)))
    (ok (unwrap! (map-get? delivery-routes { tracking-id: tracking-id }) err-not-found))
)

(define-read-only (get-notification
    (tracking-id (string-ascii 50))
    (notification-id uint))
    (ok (unwrap! (map-get? customer-notifications { tracking-id: tracking-id, notification-id: notification-id }) err-not-found))
)

(define-read-only (is-worker-authorized (worker principal))
    (ok (is-authorized-worker worker))
)

(define-read-only (get-total-parcels)
    (ok (var-get parcel-counter))
)

(define-read-only (get-event-history-count (tracking-id (string-ascii 50)))
    (ok (get-event-count tracking-id))
)

