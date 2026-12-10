YEOL 포트폴리오 - 서버 연결 버전

포함 파일
- index.html: 포트폴리오와 관리자 화면
- config.js: Supabase 프로젝트 URL과 anon public key 설정
- supabase_setup.sql: 데이터베이스, 보안 정책, 이미지 저장소 생성 SQL

중요
이 프로젝트는 Supabase 연결이 완료된 뒤 공개 운영할 수 있습니다. 현재 ZIP만으로 이미 온라인에 배포되거나 계정이 생성되는 것은 아닙니다.

설정 순서
1) supabase.com에서 새 프로젝트를 만듭니다.
2) Supabase > SQL Editor에서 supabase_setup.sql 전체를 실행합니다.
3) Supabase > Project Settings > API에서 Project URL과 anon/public key를 복사합니다.
4) config.js의 YOUR_SUPABASE_PROJECT_URL 및 YOUR_SUPABASE_ANON_PUBLIC_KEY를 실제 값으로 교체합니다. service_role key는 절대 사용하지 마세요.
5) Supabase > Authentication > Users에서 관리자 이메일/비밀번호 사용자를 생성합니다.
6) Supabase > SQL Editor에서 README 아래쪽의 관리자 등록 SQL 주석을 해제하고 이메일을 실제 관리자 이메일로 바꾸어 실행합니다.
7) Vercel 계정을 만들고 이 폴더를 GitHub 저장소에 올린 뒤 Vercel에서 해당 저장소를 Import하여 배포합니다. Framework Preset은 Other, Build Command는 비워두고 Output Directory는 프로젝트 루트로 설정합니다.
8) 배포된 주소를 열어 PORTFOLIO와 CONTACT가 로드되는지 확인하고, ADMIN에서 관리자 이메일/비밀번호로 로그인합니다.

운영 참고
- 관리자 로그인은 Supabase Auth를 사용합니다.
- 공개 방문자는 작품/카테고리/사이트 문구를 읽을 수 있지만 수정은 할 수 없습니다.
- 관리자 권한은 public.admin_users에 등록된 계정에만 부여됩니다.
- 작품 이미지와 데이터는 Supabase에 저장되어 여러 기기에서 공유됩니다.
- 업로드 허용: JPEG, PNG, WebP, GIF / 파일당 최대 20MB.
- Supabase와 Vercel 무료 요금제는 사용량 제한이 있으므로 실제 운영 전 각 서비스의 현재 제한을 확인하세요.

보안 주의
- 브라우저에 노출되는 값은 Supabase anon/public key뿐입니다. service_role key, DB 비밀번호를 config.js 또는 HTML에 절대 넣지 마세요.
- SQL 정책은 관리자 권한을 서버 측에서 검사하도록 구성되어 있습니다.
- 현재 갤러리에는 기존 시제품의 브라우저 localStorage에 있던 업로드 파일이 자동 이전되지 않습니다. 기존 이미지 파일은 서버 연결 후 관리자에서 다시 업로드해야 합니다.
