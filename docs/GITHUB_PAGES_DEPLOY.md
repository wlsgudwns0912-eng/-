# GitHub Pages 배포 가이드

이 프로젝트는 정적 HTML 앱입니다. `public_site` 폴더를 GitHub Pages로 배포하면 됩니다.

## 1. 저장소 만들기

1. GitHub에 로그인합니다.
2. 오른쪽 위 `+` 버튼을 누릅니다.
3. `New repository`를 누릅니다.
4. `Repository name`에 예: `owas-snook-table`을 입력합니다.
5. `Public`을 선택합니다.
   - GitHub Free 계정에서 무료 Pages를 쓰려면 public 저장소가 가장 단순합니다.
6. `Add a README file`은 켜도 되고 꺼도 됩니다.
7. `Create repository`를 누릅니다.

## 2. 이 폴더를 GitHub에 올리기

GitHub Desktop을 쓰는 방법이 가장 쉽습니다.

1. GitHub Desktop을 설치하고 로그인합니다.
2. `File` -> `Add local repository...`를 누릅니다.
3. 이 폴더를 선택합니다:
   `C:\Users\82106\Desktop\오와스 스눅테이블`
4. 저장소가 아니라는 안내가 나오면 `create a repository`를 선택합니다.
5. `Publish repository`를 누릅니다.
6. `Keep this code private` 체크를 끕니다.
7. `Publish Repository`를 누릅니다.

명령줄을 쓰는 경우:

```powershell
git init
git add .
git commit -m "Deploy ergonomics assessment site"
git branch -M main
git remote add origin https://github.com/<GITHUB_OWNER>/<GITHUB_REPOSITORY>.git
git push -u origin main
```

## 3. GitHub Pages 설정 버튼 순서

1. GitHub에서 방금 만든 저장소로 들어갑니다.
2. 상단 탭에서 `Settings`를 누릅니다.
3. 왼쪽 메뉴에서 `Pages`를 누릅니다.
4. `Build and deployment` 영역을 찾습니다.
5. `Source` 드롭다운을 누릅니다.
6. `GitHub Actions`를 선택합니다.
7. 저장합니다. 별도 `Save` 버튼이 보이지 않으면 선택 즉시 반영됩니다.

이 저장소에는 `.github/workflows/deploy-pages.yml` 파일이 있어서 `main` 또는 `master` 브랜치에 push될 때 자동 배포됩니다.

## 4. Actions 실행 확인

1. 저장소 상단 탭에서 `Actions`를 누릅니다.
2. 왼쪽 또는 목록에서 `Deploy GitHub Pages`를 찾습니다.
3. 실행 항목을 클릭합니다.
4. 초록 체크가 뜨면 성공입니다.
5. 저장소 `Settings` -> `Pages`로 돌아갑니다.
6. `Visit site` 버튼을 눌러 공개 사이트를 엽니다.

기본 URL 형식:

```text
https://<GITHUB_OWNER>.github.io/<GITHUB_REPOSITORY>/
```

예:

```text
https://your-github-username.github.io/owas-snook-table/
```

## 5. 토큰이 필요한 경우와 필요 없는 경우

이 프로젝트의 GitHub Pages 배포 자체에는 개인 토큰이 필요 없습니다.

- GitHub Pages 배포: 토큰 불필요
- GitHub Actions 내부 배포: GitHub가 제공하는 `GITHUB_TOKEN` 자동 사용
- GitHub Desktop으로 업로드: 브라우저 로그인만 필요
- HTTPS 명령줄 `git push`: 계정 설정에 따라 Personal Access Token이 필요할 수 있음

## 6. Personal Access Token 생성 버튼 순서

명령줄에서 `git push`할 때 비밀번호 대신 토큰을 요구하면 아래 순서로 만듭니다.

1. GitHub 오른쪽 위 프로필 사진을 누릅니다.
2. `Settings`를 누릅니다.
3. 왼쪽 맨 아래 `Developer settings`를 누릅니다.
4. `Personal access tokens`를 누릅니다.
5. 가능하면 `Fine-grained tokens`를 누릅니다.
6. `Generate new token`을 누릅니다.
7. `Token name`에 예: `owas-pages-push`를 입력합니다.
8. `Expiration`을 선택합니다. 예: `30 days` 또는 필요한 기간.
9. `Repository access`에서 `Only select repositories`를 선택합니다.
10. 이 저장소를 선택합니다.
11. `Permissions`에서 `Contents`를 찾습니다.
12. `Contents` 권한을 `Read and write`로 설정합니다.
13. `Generate token`을 누릅니다.
14. 생성된 토큰을 한 번만 복사합니다.

명령줄에서 GitHub 비밀번호를 물으면 계정 비밀번호 대신 이 토큰을 붙여 넣습니다.

## 7. env 파일 입력 방법

`.env.github-pages.example` 파일을 열고 아래처럼 본인 정보로 바꿔 메모하세요.

```env
GITHUB_OWNER=내_GitHub_아이디
GITHUB_REPOSITORY=owas-snook-table
GITHUB_DEFAULT_BRANCH=main
GITHUB_PAGES_SOURCE=GitHub Actions
GITHUB_PAGES_URL=https://내_GitHub_아이디.github.io/owas-snook-table/
CUSTOM_DOMAIN=
NEEDS_PERSONAL_ACCESS_TOKEN=false
```

이 파일은 배포 자동화에 필수는 아닙니다. GitHub 화면에서 어떤 값을 넣을지 헷갈리지 않도록 만든 체크리스트입니다.

## 8. 개인 도메인을 쓰는 경우

개인 도메인이 있으면 `Settings` -> `Pages` -> `Custom domain`에 도메인을 입력합니다.

예:

```text
ergonomics.example.com
```

도메인 DNS에는 GitHub Pages 안내에 맞춰 `CNAME` 또는 apex 도메인용 레코드를 추가해야 합니다. 도메인이 없다면 이 단계는 건너뜁니다.
