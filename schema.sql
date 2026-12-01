-- Supabase SQL Editor에서 전체 실행하세요.
create table if not exists public.participants (
  id text primary key,
  generation text not null check (generation in ('1기','2기','3기')),
  nickname text not null,
  display_order integer not null
);

create table if not exists public.submissions (
  id uuid primary key default gen_random_uuid(),
  participant_id text not null references public.participants(id),
  current_nickname text not null,
  score integer not null check (score between 0 and 100),
  image_path text not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now()
);

alter table public.participants enable row level security;
alter table public.submissions enable row level security;

drop policy if exists "participants readable by everyone" on public.participants;
create policy "participants readable by everyone"
on public.participants for select to anon, authenticated using (true);

drop policy if exists "public can submit" on public.submissions;
create policy "public can submit"
on public.submissions for insert to anon, authenticated with check (status = 'pending');

drop policy if exists "public can read approved submissions" on public.submissions;
create policy "public can read approved submissions"
on public.submissions for select to anon, authenticated using (status = 'approved');

drop policy if exists "admins can read all submissions" on public.submissions;
create policy "admins can read all submissions"
on public.submissions for select to authenticated using (true);

drop policy if exists "admins can update submissions" on public.submissions;
create policy "admins can update submissions"
on public.submissions for update to authenticated using (true) with check (true);

-- 스크린샷 버킷: Public으로 생성해야 공개 리더보드의 썸네일을 표시할 수 있습니다.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('rune-screenshots', 'rune-screenshots', true, 10485760, array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update set public = true, file_size_limit = 10485760;

drop policy if exists "anyone can upload rune screenshots" on storage.objects;
create policy "anyone can upload rune screenshots"
on storage.objects for insert to anon, authenticated
with check (bucket_id = 'rune-screenshots');

drop policy if exists "public can view rune screenshots" on storage.objects;
create policy "public can view rune screenshots"
on storage.objects for select to anon, authenticated
using (bucket_id = 'rune-screenshots');

drop policy if exists "admins can delete rune screenshots" on storage.objects;
create policy "admins can delete rune screenshots"
on storage.objects for delete to authenticated
using (bucket_id = 'rune-screenshots');

-- 참가자 64명 등록
insert into public.participants (id, generation, nickname, display_order) values
('G1-01','1기',"Joat같은게임",1),
('G1-02','1기',"그대",2),
('G1-03','1기',"암부",3),
('G1-04','1기',"도강윤",4),
('G1-05','1기',"불무희",5),
('G1-06','1기',"탈주한햄스터",6),
('G1-07','1기',"철책선불곰",7),
('G1-08','1기',"Louis",8),
('G1-09','1기',"통수님사랑해요",9),
('G1-10','1기',"꽁꽁새우",10),
('G1-11','1기',"러뷴",11),
('G1-12','1기',"크림마루",12),
('G1-13','1기',"호감도",13),
('G1-14','1기',"성빠이",14),
('G1-15','1기',"대마왕-",15),
('G1-16','1기',"로냐뮤즈",16),
('G1-17','1기',"IRRE이레",17),
('G1-18','1기',"내빛암버프좀",18),
('G1-19','1기',"Rtype",19),
('G1-20','1기',"재영이",20),
('G1-21','1기',"콕!!",21),
('G1-22','1기',"월진-",22),
('G1-23','1기',"김포5일장",23),
('G1-24','1기',"김재원짱",24),
('G1-25','1기',"살기힘들어",25),
('G1-26','1기',"니방내방거실",26),
('G1-27','1기',"곰돌아부탁해",27),
('G1-28','1기',"협",28),
('G1-29','1기',"기분이좋아보영",29),
('G2-01','2기',"[슈]가_도핑",1),
('G2-02','2기',"[슈]호타키",2),
('G2-03','2기',"[슈]꾸엉이♡",3),
('G2-04','2기',"은혁님",4),
('G2-05','2기',"불차은우",5),
('G2-06','2기',"[슈]팡맨",6),
('G2-07','2기',"데빌이야",7),
('G2-08','2기',"Zi존윤석S2",8),
('G2-09','2기',"파워공대생",9),
('G2-10','2기',"DiamondA",10),
('G2-11','2기',"스다치",11),
('G2-12','2기',"합성동1짱",12),
('G2-13','2기',"슈뤠딩거",13),
('G2-14','2기',"DFChicken",14),
('G2-15','2기',"옆집형",15),
('G2-16','2기',"[슈]레이",16),
('G2-17','2기',"강고래",17),
('G2-18','2기',"깨득이",18),
('G2-19','2기',"숲지기",19),
('G2-20','2기',"이서.",20),
('G2-21','2기',"대명제국",21),
('G2-22','2기',"로운빠",22),
('G2-23','2기',"에벨리아",23),
('G2-24','2기',"틀려",24),
('G2-25','2기',"드롭율",25),
('G2-26','2기',"댓바람",26),
('G2-27','2기',"똘기",27),
('G2-28','2기',"올인",28),
('G3-01','3기',"[슈]_puppies",1),
('G3-02','3기',"조커",2),
('G3-03','3기',"[슈]백구",3),
('G3-04','3기',"간지배바지",4),
('G3-05','3기',"[슈]라임",5),
('G3-06','3기',"얼루기",6),
('G3-07','3기',"어도비º",7)
on conflict (id) do update set generation=excluded.generation, nickname=excluded.nickname, display_order=excluded.display_order;
