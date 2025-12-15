# Self-hosted News Aggregation with n8n + Discord

로컬 Docker Compose로 n8n을 띄워 보안/AI RSS 뉴스를 수집하고, 카테고리별로 Discord 웹훅에 보내는 워크플로우를 만드는 튜토리얼입니다.

## 1) 준비물
- Docker & Docker Compose 설치
- Discord 서버에서 채널 웹훅 URL (채널 설정 → Integrations → Webhooks)

## 2) n8n 올리기
1. 저장소 루트에서 컨테이너 실행:
   ```bash
   docker compose up -d
   ```
2. 최초 실행 시 데이터는 `./n8n_data`에, 로컬 파일 접근은 `./files`에 저장됩니다. `N8N_SECURE_FILE_SYSTEM=0` 덕분에 `/files` 같은 로컬 경로를 Code 노드 등에서 바로 읽을 수 있습니다.
3. 브라우저에서 http://localhost:5678 접속 후 계정 생성.

> 중지 시 `docker compose down` (데이터는 볼륨에 남습니다).

## 3) 워크플로우 빌드
아래 순서대로 n8n Editor에서 노드를 배치하고 연결하세요.

1. **Schedule Trigger**  
   - Trigger → Schedule → Every Hour 선택. (테스트 시에는 Every Minute로 잠시 조정 가능)

2. **Code (Define Sources)**  
   - Function → Code 노드 추가, 아래 JS 붙여넣기:
   ```javascript
   const feedSources = [
     // Security Feeds
     { source: "The Hacker News", url: "https://feeds.feedburner.com/TheHackersNews", category: "Security", lang: "EN" },
     { source: "Bleeping Computer", url: "https://www.bleepingcomputer.com/feed/", category: "Security", lang: "EN" },
     { source: "Dark Reading", url: "https://www.darkreading.com/rss.xml", category: "Security", lang: "EN" },
     { source: "Krebs on Security", url: "https://krebsonsecurity.com/feed/", category: "Security", lang: "EN" },
     { source: "Schneier on Security", url: "https://www.schneier.com/feed/atom/", category: "Security", lang: "EN" },
     { source: "The Register", url: "https://www.theregister.com/security/headlines.atom", category: "Security", lang: "EN" },
     { source: "SecurityWeek", url: "https://www.securityweek.com/feed/", category: "Security", lang: "EN" },
     { source: "DailySecu", url: "https://www.dailysecu.com/rss/all.xml", category: "Security", lang: "KR" },
     { source: "BoanNews", url: "https://www.boannews.com/media/news_rss.xml", category: "Security", lang: "KR" },
     // AI Feeds
     { source: "MIT Tech Review", url: "https://www.technologyreview.com/feed/", category: "AI", lang: "EN" },
     { source: "The Batch", url: "https://www.deeplearning.ai/the-batch/feed/", category: "AI", lang: "EN" },
     { source: "Hugging Face", url: "https://huggingface.co/blog/feed.xml", category: "AI", lang: "EN" },
     { source: "TechCrunch AI", url: "https://techcrunch.com/category/artificial-intelligence/feed/", category: "AI", lang: "EN" },
     { source: "AI Times", url: "https://www.aitimes.com/rss/all.xml", category: "AI", lang: "KR" }
   ];

   return feedSources.map(feed => ({ json: feed }));
   ```

3. **Split In Batches**  
   - Batch Size: `1` (피드 하나씩 순회)
   - Code 노드 → Split In Batches 연결

4. **RSS Feed Read**  
   - URL: `{{$json["url"]}}` (코드 노드에서 받은 URL 사용)
   - Output에서 기사 아이템들이 배열로 나옵니다.

5. **IF 또는 Switch (카테고리 분기)**  
   - 단일 웹훅만 쓸 경우: Switch 없이 진행하고, 나중에 메시지 포맷에 이모지로 구분.
   - 별도 웹훅 2개 사용할 경우: Switch 기준을 `{{$json["category"]}}`로 잡아 `Security`/`AI` 분기 후 각 라인에 해당 Discord 노드 연결.

6. **(선택) Code/Function Item: 메시지 포맷팅**  
   - 각 RSS 아이템의 `title`/`link`를 Discord에 맞게 변환:
   ```javascript
   return items.map(item => {
     const category = item.json.category;
     const emoji = category === "Security" ? "🛡️" : "🤖";
     return {
       json: {
         content: `${emoji} [${category}] ${item.json.title} - ${item.json.link}`
       }
     };
   });
   ```

7. **Discord (or HTTP Request) 노드**  
   - Discord 노드: Webhook URL 입력, `Content` 필드에 이전 단계 `content` 사용.
   - HTTP Request 노드 대안:
     - Method: POST
     - URL: `<디스코드 웹훅 URL>`
     - Body Content Type: JSON
     - JSON/Raw Parameters: `{ "content": "{{$json[\"content\"]}}" }`

8. **Loop 설정**  
   - Split In Batches의 Next 노드를 다시 RSS 앞단으로 연결해 모든 피드 처리 후 완료.

## 4) 실행·테스트 팁
- 에디터 우측 상단 **Execute Workflow**로 수동 실행 후 Discord 채널에서 메시지 확인.
- 테스트 시 Schedule을 일시적으로 1분으로 줄였다가, 안정화 후 1시간으로 되돌리세요.
- 한글 피드(KR)도 UTF-8로 정상 전송됩니다.

## 5) 자주 묻는 문제
- 포트 충돌 시 `docker-compose.yml`의 포트 매핑을 `5679:5678`처럼 바꾼 뒤 `docker compose up -d --force-recreate`.
- 웹훅 보안을 위해 공개 저장소에 올릴 때는 URL을 환경변수나 Credentials에 넣고, 커밋 대상에서 제외하세요.
