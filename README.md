# AI Customer Inquiry Triage (n8n + Gemini)

An n8n workflow that reads incoming customer messages, uses AI to classify each one, and turns an unsorted inbox into a prioritized report for the support team, with urgent cases split out automatically.

![n8n workflow](docs/images/1_workflow.png)

## What it does

For every customer message (Indonesian or English), the AI returns structured data:

| Field | Example |
|---|---|
| Category | Damaged or Wrong Item, Payment / Refund, Order Status / Delivery, Product Question, ... (9 fixed options) |
| Urgency | High / Medium / Low, based on written rules |
| Sentiment | Negative / Neutral / Positive |
| Order ID | Extracted from the text, e.g. `ORD-01079` |
| Summary | One English sentence for the support team |
| Suggested reply | A polite draft in the customer's own language |

Results are saved to `triage_report.xlsx`, and every **High** urgency message is also written to `urgent_alerts.csv` (in a real setup, this branch would notify the team on Slack, email, or Telegram).

![AI triage output](docs/images/2_ai_output.png)

## Results on the sample inbox

20 messages processed in about 90 seconds: **6 High, 5 Medium, 9 Low**. Damaged items, wrong items, a double charge, a broken checkout, and a delayed refund with a threat to report to the consumer agency (YLKI) were all flagged High. Compliments and product questions were marked Low. Every order ID mentioned in a message was extracted correctly.

## How it works

| Node | Purpose |
|---|---|
| Run Triage | Starts the run (can be swapped for a schedule, webhook, form, or email trigger) |
| Read Inquiries CSV / Parse CSV Rows | Loads the messages, one item per message |
| Build Gemini Request | Builds the prompt and a **response schema** that forces the AI to answer with fixed fields and allowed values only |
| Gemini: Classify & Draft Reply | Calls the Gemini API, one message at a time with a short pause to stay within the free-tier rate limit, and **retries automatically** if the API is busy |
| Merge AI Result | Joins the AI answer with the original message. If an answer cannot be read, the message is kept and marked for manual review instead of being lost |
| Convert to Excel / Save Triage Report | Writes the full report |
| Is Urgent? / Save Urgent Alerts | Routes High-urgency messages to a separate alert file |

## Guarding against AI hallucination

In the first test run, a customer asked *"Do you ship to Singapore?"* and the AI's draft reply said **"Yes, we do ship to Singapore"**, a policy it could not know. A reply like that could commit the store to something it cannot deliver.

The prompt now tells the model it does not know the store's policies and must never confirm shipping destinations, stock dates, certifications, prices, discounts, refunds, or delivery dates. After the change, the reply became:

> *"Thank you for your interest in our Arabika Gayo. We will check our shipping options to Singapore and confirm the details for you shortly."*

The same rule now keeps replies to halal-certification and restock questions from inventing answers. Drafts are meant to be reviewed by a person before sending.

## Run it yourself

1. Install [Node.js](https://nodejs.org/) 24 or newer, then install n8n in this folder:
   ```bash
   cd n8n-app && npm init -y && npm install n8n
   ```
2. Get a free Gemini API key from [Google AI Studio](https://aistudio.google.com/) and create a `.env` file (see `.env.example`):
   ```
   GEMINI_API_KEY=your-key-here
   ```
3. Start n8n with `start_n8n.bat` (Windows), open http://localhost:5678, and import `workflows/inquiry-triage.json`.
4. Update the file paths in the **Read Inquiries CSV**, **Save Triage Report**, and **Save Urgent Alerts** nodes if your folder is different, then click **Execute workflow**.

Optional: set `GEMINI_MODEL` in `.env` to use a different Gemini model (default: `gemini-3.5-flash-lite`).

The API key is read from the environment and never stored in the workflow file. `.env` and the local n8n database are excluded from Git.

## Project structure

```
ai-inquiry-triage/
├── workflows/inquiry-triage.json   # the n8n workflow (import this)
├── sample_data/inquiries.csv       # 20 sample customer messages
├── start_n8n.bat                   # starts n8n with the key from .env
├── .env.example                    # template for the API key
└── docs/images/                    # screenshots for this README
```

## About the data

The store, customers, and messages are **fictional**, written to cover the situations a real support inbox sees: complaints, payment problems, cancellations, bulk orders, product questions, suggestions, and compliments.

## Skills demonstrated

n8n workflow automation, LLM integration (Google Gemini API), prompt design with structured JSON output, error handling and retries, rate-limit handling, conditional routing, Excel/CSV output, and responsible AI use (preventing hallucinated commitments).

## Author

**Adira Danuarta**, Python & AI automation. [LinkedIn](https://www.linkedin.com/in/adira-danuarta)
