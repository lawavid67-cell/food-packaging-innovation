(define-map material-research
  { research-id: uint }
  {
    material-name: (string-ascii 100),
    researcher: principal,
    biodegradability: uint,
    strength-rating: uint,
    cost-per-unit: uint,
    research-timestamp: uint
  }
)

(define-map design-tests
  { test-id: uint }
  {
    material-id: uint,
    design-name: (string-ascii 100),
    test-type: (string-ascii 50),
    result-score: uint,
    approved: bool,
    test-timestamp: uint
  }
)

(define-map sustainability-assessments
  { assessment-id: uint }
  {
    material-id: uint,
    carbon-footprint: uint,
    recyclability-score: uint,
    environmental-rating: uint,
    assessment-date: uint
  }
)

(define-map commercialization-projects
  { project-id: uint }
  {
    material-id: uint,
    project-name: (string-ascii 100),
    development-stage: (string-ascii 50),
    market-readiness: uint,
    estimated-launch: uint,
    funding-status: (string-ascii 30)
  }
)

(define-data-var research-counter uint u0)
(define-data-var test-counter uint u0)
(define-data-var assessment-counter uint u0)
(define-data-var project-counter uint u0)
(define-data-var sequence-id uint u0)

(define-constant min-strength-rating u70)
(define-constant min-biodegradability u40)

(define-public (submit-material-research
  (material-name (string-ascii 100))
  (biodegradability uint)
  (strength-rating uint)
  (cost-per-unit uint)
)
  (let ((research-id (var-get research-counter)))
    (asserts! (>= strength-rating min-strength-rating) (err u101))
    (asserts! (>= biodegradability min-biodegradability) (err u102))
    (map-set material-research
      { research-id: research-id }
      {
        material-name: material-name,
        researcher: tx-sender,
        biodegradability: biodegradability,
        strength-rating: strength-rating,
        cost-per-unit: cost-per-unit,
        research-timestamp: (var-get sequence-id)
      }
    )
    (var-set research-counter (+ research-id u1))
    (var-set sequence-id (+ (var-get sequence-id) u1))
    (ok research-id)
  )
)

(define-public (conduct-design-test
  (material-id uint)
  (design-name (string-ascii 100))
  (test-type (string-ascii 50))
  (result-score uint)
)
  (let ((test-id (var-get test-counter)))
    (asserts! (<= result-score u100) (err u201))
    (map-set design-tests
      { test-id: test-id }
      {
        material-id: material-id,
        design-name: design-name,
        test-type: test-type,
        result-score: result-score,
        approved: (>= result-score u75),
        test-timestamp: (var-get sequence-id)
      }
    )
    (var-set test-counter (+ test-id u1))
    (var-set sequence-id (+ (var-get sequence-id) u1))
    (ok test-id)
  )
)

(define-public (assess-sustainability
  (material-id uint)
  (carbon-footprint uint)
  (recyclability-score uint)
)
  (let (
    (assessment-id (var-get assessment-counter))
    (env-rating (/ (+ carbon-footprint recyclability-score) u2))
  )
    (asserts! (<= carbon-footprint u200) (err u301))
    (map-set sustainability-assessments
      { assessment-id: assessment-id }
      {
        material-id: material-id,
        carbon-footprint: carbon-footprint,
        recyclability-score: recyclability-score,
        environmental-rating: env-rating,
        assessment-date: (var-get sequence-id)
      }
    )
    (var-set assessment-counter (+ assessment-id u1))
    (var-set sequence-id (+ (var-get sequence-id) u1))
    (ok assessment-id)
  )
)

(define-public (launch-commercialization
  (material-id uint)
  (project-name (string-ascii 100))
  (market-readiness uint)
  (estimated-launch uint)
)
  (let ((project-id (var-get project-counter)))
    (asserts! (<= market-readiness u100) (err u401))
    (map-set commercialization-projects
      { project-id: project-id }
      {
        material-id: material-id,
        project-name: project-name,
        development-stage: "approved",
        market-readiness: market-readiness,
        estimated-launch: estimated-launch,
        funding-status: "active"
      }
    )
    (var-set project-counter (+ project-id u1))
    (ok project-id)
  )
)

(define-read-only (get-material-research (research-id uint))
  (map-get? material-research { research-id: research-id })
)

(define-read-only (get-design-test (test-id uint))
  (map-get? design-tests { test-id: test-id })
)

(define-read-only (get-sustainability-assessment (assessment-id uint))
  (map-get? sustainability-assessments { assessment-id: assessment-id })
)

(define-read-only (get-commercialization-project (project-id uint))
  (map-get? commercialization-projects { project-id: project-id })
)

