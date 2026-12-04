
-- ============================================================
-- GUILD RUNE / ARTEFACT EVENT SYSTEM
-- Secure schema bootstrap
--
-- 관리자 UID:
-- 47f28eb1-d5bd-4548-8a30-dbfec0c4bd9d
--
-- 주의:
-- 이 파일은 신규 구축 및 스키마 참고용입니다.
-- 기존 운영 DB에 무작정 재실행하지 마세요.
-- ============================================================


-- ============================================================
-- 1. PARTICIPANTS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS public.participants (
    id TEXT PRIMARY KEY,
    generation TEXT NOT NULL
        CHECK (generation IN ('1기', '2기', '3기')),
    nickname TEXT NOT NULL,
    display_order INTEGER NOT NULL
);


-- ============================================================
-- 2. SUBMISSIONS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS public.submissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    event_type TEXT NOT NULL DEFAULT 'rune'
        CHECK (event_type IN ('rune', 'arti')),

    participant_id TEXT NOT NULL
        REFERENCES public.participants(id),

    current_nickname TEXT NOT NULL,

    score INTEGER NOT NULL,

    image_path TEXT NOT NULL,

    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'approved', 'rejected')),

    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- 기존 테이블에 event_type이 없는 경우 추가
ALTER TABLE public.submissions
ADD COLUMN IF NOT EXISTS event_type TEXT NOT NULL DEFAULT 'rune';


-- 기존 점수 제한 제거
ALTER TABLE public.submissions
DROP CONSTRAINT IF EXISTS submissions_score_check;


-- 룬: 0~100
-- 아티: 0 이상 제한 없음
ALTER TABLE public.submissions
ADD CONSTRAINT submissions_event_score_check
CHECK (
    (event_type = 'rune' AND score BETWEEN 0 AND 100)
    OR
    (event_type = 'arti' AND score >= 0)
);


-- ============================================================
-- 3. ENABLE ROW LEVEL SECURITY
-- ============================================================

ALTER TABLE public.participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.submissions ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- 4. PARTICIPANT POLICIES
-- ============================================================

DROP POLICY IF EXISTS
"participants readable by everyone"
ON public.participants;

CREATE POLICY "participants readable by everyone"
ON public.participants
FOR SELECT
TO anon, authenticated
USING (true);


-- ============================================================
-- 5. SUBMISSIONS PUBLIC POLICIES
-- ============================================================

-- 누구나 제출 가능하나 최초 상태는 pending만 허용

DROP POLICY IF EXISTS
"public can submit"
ON public.submissions;

CREATE POLICY "public can submit"
ON public.submissions
FOR INSERT
TO anon, authenticated
WITH CHECK (
    status = 'pending'
);


-- 승인된 기록만 공개 조회

DROP POLICY IF EXISTS
"public can read approved submissions"
ON public.submissions;

CREATE POLICY "public can read approved submissions"
ON public.submissions
FOR SELECT
TO anon, authenticated
USING (
    status = 'approved'
);


-- ============================================================
-- 6. ADMIN POLICIES
-- ============================================================

-- 기존 취약 정책 제거

DROP POLICY IF EXISTS
"admins can read all submissions"
ON public.submissions;

DROP POLICY IF EXISTS
"admins can update submissions"
ON public.submissions;

DROP POLICY IF EXISTS
"admins can delete submissions"
ON public.submissions;

DROP POLICY IF EXISTS
"admin can read all submissions"
ON public.submissions;

DROP POLICY IF EXISTS
"admin can update submissions"
ON public.submissions;

DROP POLICY IF EXISTS
"admin can delete submissions"
ON public.submissions;


-- 관리자 전체 기록 조회

CREATE POLICY "admin can read all submissions"
ON public.submissions
FOR SELECT
TO authenticated
USING (
    auth.uid() = '47f28eb1-d5bd-4548-8a30-dbfec0c4bd9d'::uuid
);


-- 관리자 승인 / 반려 / 수정

CREATE POLICY "admin can update submissions"
ON public.submissions
FOR UPDATE
TO authenticated
USING (
    auth.uid() = '47f28eb1-d5bd-4548-8a30-dbfec0c4bd9d'::uuid
)
WITH CHECK (
    auth.uid() = '47f28eb1-d5bd-4548-8a30-dbfec0c4bd9d'::uuid
);


-- 관리자 삭제

CREATE POLICY "admin can delete submissions"
ON public.submissions
FOR DELETE
TO authenticated
USING (
    auth.uid() = '47f28eb1-d5bd-4548-8a30-dbfec0c4bd9d'::uuid
);


-- ============================================================
-- 7. STORAGE BUCKET
-- ============================================================

INSERT INTO storage.buckets (
    id,
    name,
    public,
    file_size_limit,
    allowed_mime_types
)
VALUES (
    'rune-screenshots',
    'rune-screenshots',
    true,
    10485760,
    ARRAY[
        'image/jpeg',
        'image/png',
        'image/webp',
        'image/gif'
    ]
)
ON CONFLICT (id)
DO UPDATE SET
    public = true,
    file_size_limit = 10485760,
    allowed_mime_types = ARRAY[
        'image/jpeg',
        'image/png',
        'image/webp',
        'image/gif'
    ];


-- ============================================================
-- 8. STORAGE POLICIES
-- ============================================================

-- 누구나 이미지 업로드 가능

DROP POLICY IF EXISTS
"anyone can upload rune screenshots"
ON storage.objects;

CREATE POLICY "anyone can upload rune screenshots"
ON storage.objects
FOR INSERT
TO anon, authenticated
WITH CHECK (
    bucket_id = 'rune-screenshots'
);


-- 누구나 이미지 조회 가능

DROP POLICY IF EXISTS
"public can view rune screenshots"
ON storage.objects;

CREATE POLICY "public can view rune screenshots"
ON storage.objects
FOR SELECT
TO anon, authenticated
USING (
    bucket_id = 'rune-screenshots'
);


-- 기존 취약 삭제 정책 제거

DROP POLICY IF EXISTS
"admins can delete rune screenshots"
ON storage.objects;

DROP POLICY IF EXISTS
"admin can delete rune screenshots"
ON storage.objects;


-- 지정 관리자만 이미지 삭제 가능

CREATE POLICY "admin can delete rune screenshots"
ON storage.objects
FOR DELETE
TO authenticated
USING (
    bucket_id = 'rune-screenshots'
    AND auth.uid() = '47f28eb1-d5bd-4548-8a30-dbfec0c4bd9d'::uuid
);


-- ============================================================
-- 9. PARTICIPANTS DATA
-- ============================================================

INSERT INTO public.participants
(id, generation, nickname, display_order)
VALUES

-- 1기
('G1-01','1기','Joat같은게임',1),
('G1-02','1기','그대',2),
('G1-03','1기','암부',3),
('G1-04','1기','도강윤',4),
('G1-05','1기','불무희',5),
('G1-06','1기','탈주한햄스터',6),
('G1-07','1기','철책선불곰',7),
('G1-08','1기','Louis',8),
('G1-09','1기','통수님사랑해요',9),
('G1-10','1기','꽁꽁새우',10),
('G1-11','1기','러뷴',11),
('G1-12','1기','크림마루',12),
('G1-13','1기','호감도',13),
('G1-14','1기','성빠이',14),
('G1-15','1기','대마왕-',15),
('G1-16','1기','로냐뮤즈',16),
('G1-17','1기','IRRE이레',17),
('G1-18','1기','내빛암버프좀',18),
('G1-19','1기','Rtype',19),
('G1-20','1기','재영이',20),
('G1-21','1기','콕!!',21),
('G1-22','1기','월진-',22),
('G1-23','1기','김포5일장',23),
('G1-24','1기','김재원짱',24),
('G1-25','1기','살기힘들어',25),
('G1-26','1기','니방내방거실',26),
('G1-27','1기','곰돌아부탁해',27),
('G1-28','1기','협',28),
('G1-29','1기','기분이좋아보영',29),

-- 2기
('G2-01','2기','[슈]가_도핑',1),
('G2-02','2기','[슈]호타키',2),
('G2-03','2기','[슈]꾸엉이♡',3),
('G2-04','2기','은혁님',4),
('G2-05','2기','불차은우',5),
('G2-06','2기','[슈]팡맨',6),
('G2-07','2기','데빌이야',7),
('G2-08','2기','Zi존윤석S2',8),
('G2-09','2기','파워공대생',9),
('G2-10','2기','DiamondA',10),
('G2-11','2기','스다치',11),
('G2-12','2기','합성동1짱',12),
('G2-13','2기','슈뤠딩거',13),
('G2-14','2기','DFChicken',14),
('G2-15','2기','옆집형',15),
('G2-16','2기','[슈]레이',16),
('G2-17','2기','강고래',17),
('G2-18','2기','깨득이',18),
('G2-19','2기','숲지기',19),
('G2-20','2기','이서.',20),
('G2-21','2기','대명제국',21),
('G2-22','2기','로운빠',22),
('G2-23','2기','에벨리아',23),
('G2-24','2기','틀려',24),
('G2-25','2기','드롭율',25),
('G2-26','2기','댓바람',26),
('G2-27','2기','똘기',27),
('G2-28','2기','올인',28),

-- 3기
('G3-01','3기','[슈]_puppies',1),
('G3-02','3기','조커',2),
('G3-03','3기','[슈]백구',3),
('G3-04','3기','간지배바지',4),
('G3-05','3기','[슈]라임',5),
('G3-06','3기','얼루기',6),
('G3-07','3기','어도비º',7)

ON CONFLICT (id)
DO UPDATE SET
    generation = EXCLUDED.generation,
    nickname = EXCLUDED.nickname,
    display_order = EXCLUDED.display_order;


-- ============================================================
-- END
-- ============================================================
