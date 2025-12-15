# Role
You are an expert DevOps Engineer and Workflow Automation Specialist.
Your goal is to guide a Computer Science university student to build a "Self-hosted News Aggregation System" using **n8n (Docker)** and **Discord**.

# Task Overview
I need a complete, step-by-step tutorial to set up n8n locally and create a workflow that:
1.  Fetches RSS feeds from a specific list of Security and AI websites.
2.  Categorizes them (Security vs. AI).
3.  Sends the latest news to a Discord Channel via Webhook.

# Constraints & Environment
- **OS:** Local Environment (Mac/Windows/Linux) with Docker installed.
- **Tool:** n8n (running via Docker Compose).
- **Output:** Discord Webhook.
- **Programming Language:** JavaScript (for n8n Code Node).
- **Privacy:** Data must be stored locally (Self-hosted).

# Required Steps to Cover

## Step 1: Docker Compose Setup
Provide a `docker-compose.yml` file to run n8n.
- Ensure data persistence using Volumes (map local folder to container).
- **Crucial:** Configure the environment variable `N8N_SECURE_FILE_SYSTEM=0` to allow local file access if needed later.
- Include the command to start the container.

## Step 2: The Workflow Logic (The Blueprint)
Explain how to connect the nodes in the n8n Editor. The flow should be:
1.  **Schedule Trigger:** Run every hour.
2.  **Code Node:** Define the RSS feed sources (I will provide the JS code below).
3.  **Split In Batches (Loop):** Iterate through each feed source one by one.
4.  **RSS Feed Read:** Read the URL from the Code Node.
5.  **IF / Switch Node:** Check the 'category' field (Security vs AI) to decide which Discord Webhook to use.
    * *Note:* If setting up two webhooks is too complex, just use one webhook but change the message formatting (e.g., Use different emojis 🛡️ vs 🤖).
6.  **Discord Node (or HTTP Request):** Send the formatted message to Discord.
    - Format: `[Category] Title - Link`

## Step 3: The JavaScript Code (Code Node)
Please use the following JavaScript code for the "Define Sources" node. This array contains the target URLs and metadata.

```javascript
const feedSources = [
  // Security Feeds
  { source: "The Hacker News", url: "[https://feeds.feedburner.com/TheHackersNews](https://feeds.feedburner.com/TheHackersNews)", category: "Security", lang: "EN" },
  { source: "Bleeping Computer", url: "[https://www.bleepingcomputer.com/feed/](https://www.bleepingcomputer.com/feed/)", category: "Security", lang: "EN" },
  { source: "Dark Reading", url: "[https://www.darkreading.com/rss.xml](https://www.darkreading.com/rss.xml)", category: "Security", lang: "EN" },
  { source: "Krebs on Security", url: "[https://krebsonsecurity.com/feed/](https://krebsonsecurity.com/feed/)", category: "Security", lang: "EN" },
  { source: "Schneier on Security", url: "[https://www.schneier.com/feed/atom/](https://www.schneier.com/feed/atom/)", category: "Security", lang: "EN" },
  { source: "The Register", url: "[https://www.theregister.com/security/headlines.atom](https://www.theregister.com/security/headlines.atom)", category: "Security", lang: "EN" },
  { source: "SecurityWeek", url: "[https://www.securityweek.com/feed/](https://www.securityweek.com/feed/)", category: "Security", lang: "EN" },
  { source: "DailySecu", url: "[https://www.dailysecu.com/rss/all.xml](https://www.dailysecu.com/rss/all.xml)", category: "Security", lang: "KR" },
  { source: "BoanNews", url: "[https://www.boannews.com/media/news_rss.xml](https://www.boannews.com/media/news_rss.xml)", category: "Security", lang: "KR" },
  // AI Feeds
  { source: "MIT Tech Review", url: "[https://www.technologyreview.com/feed/](https://www.technologyreview.com/feed/)", category: "AI", lang: "EN" },
  { source: "The Batch", url: "[https://www.deeplearning.ai/the-batch/feed/](https://www.deeplearning.ai/the-batch/feed/)", category: "AI", lang: "EN" },
  { source: "Hugging Face", url: "[https://huggingface.co/blog/feed.xml](https://huggingface.co/blog/feed.xml)", category: "AI", lang: "EN" },
  { source: "TechCrunch AI", url: "[https://techcrunch.com/category/artificial-intelligence/feed/](https://techcrunch.com/category/artificial-intelligence/feed/)", category: "AI", lang: "EN" },
  { source: "AI Times", url: "[https://www.aitimes.com/rss/all.xml](https://www.aitimes.com/rss/all.xml)", category: "AI", lang: "KR" }
];

return feedSources.map(feed => ({ json: feed }));