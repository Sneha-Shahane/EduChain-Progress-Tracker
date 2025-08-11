;; EduChain Progress Tracker
;; On-chain system to record and verify student course progress

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-course-exists (err u101))
(define-constant err-course-not-found (err u102))
(define-constant err-student-not-enrolled (err u103))
(define-constant err-invalid-progress (err u104))

;; Data structures
(define-map courses uint
  { name: (string-ascii 50),
    total-modules: uint })

(define-map student-progress
  { student: principal, course-id: uint }
  { completed-modules: uint })

(define-data-var course-counter uint u0)

;; PUBLIC FUNCTIONS

;; Add a new course (Only owner)
(define-public (add-course (course-name (string-ascii 50)) (total-modules uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> total-modules u0) err-invalid-progress)
    (var-set course-counter (+ (var-get course-counter) u1))
    (map-set courses (var-get course-counter)
             { name: course-name, total-modules: total-modules })
    (ok (var-get course-counter))))

;; Enroll student in a course
(define-public (enroll (course-id uint))
  (begin
    (asserts! (is-some (map-get? courses course-id)) err-course-not-found)
    (map-set student-progress { student: tx-sender, course-id: course-id }
             { completed-modules: u0 })
    (ok true)))

;; Update student progress
(define-public (update-progress (course-id uint) (new-completed uint))
  (begin
    (asserts! (is-some (map-get? courses course-id)) err-course-not-found)
    (let ((record (map-get? student-progress { student: tx-sender, course-id: course-id })))
      (asserts! (is-some record) err-student-not-enrolled)
      (let ((course (unwrap-panic (map-get? courses course-id))))
        (asserts! (<= new-completed (get total-modules course)) err-invalid-progress)
        (map-set student-progress { student: tx-sender, course-id: course-id }
                 { completed-modules: new-completed })
        (ok true)))))

;; READ-ONLY FUNCTIONS

;; Get course info
(define-read-only (get-course (course-id uint))
  (ok (map-get? courses course-id)))

;; Get student's progress in a course
(define-read-only (get-student-progress (student principal) (course-id uint))
  (ok (map-get? student-progress { student: student, course-id: course-id })))

;; Get total courses
(define-read-only (get-total-courses)
  (ok (var-get course-counter)))
