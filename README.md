<div align="center">

# Subscription Tracker

**Recurring expenses, made visible.**  
A full-stack Rails application for managing subscriptions, understanding spending, and keeping track of renewals across billing cycles and currencies.

![Rails](https://img.shields.io/badge/Rails-8-CC0000?logo=rubyonrails&logoColor=white&style=flat-square) ![Ruby](https://img.shields.io/badge/Ruby-3.3.8-CC342D?logo=ruby&logoColor=white&style=flat-square) ![SQLite](https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white&style=flat-square) ![Tailwind](https://img.shields.io/badge/Tailwind_CSS-4-06B6D4?logo=tailwindcss&logoColor=white&style=flat-square) ![Tests](https://img.shields.io/badge/Tests-RSpec%20%2B%20Rails-555?style=flat-square)

[Features](#key-features) · [Screenshots](#demo--screenshots) · [Architecture](#architecture--data-flow) · [Engineering](#technical-challenges--solutions) · [Run locally](#getting-started)

</div>

## At a glance

- **Product:** recurring subscription and expense management, with historical reporting.
- **Core engineering:** financial normalization, external FX integration, domain lifecycle logic, audit history, and role-aware user relationships.
- **Approach:** Rails MVC, relational persistence, service objects, server-rendered UI, and automated quality tooling.
- **Status:** source-code-backed portfolio project; public production availability and test outcomes are not asserted.

## Overview & motivation

Subscription costs are fragmented across services, currencies, renewal schedules, and changing prices. A list of subscriptions alone does not answer the important questions: **What am I paying each month? How has that changed? Which subscriptions are due for renewal?**

**Subscription Tracker** consolidates recurring subscriptions and historical spending into a single Rails application. It combines subscription lifecycle management, financial normalization, charts, user roles, historical records, and renewal-related workflows.

I built this project to work through the engineering challenges of a real database-backed product: **designing domain relationships, implementing financial business rules, integrating external APIs, handling authorization, and maintaining testable code**. It goes beyond basic CRUD by connecting operational workflows with financial reporting.

> **Verification note:** Features below are described from the supplied source archive. A public deployment, production scheduling, passing CI run, and performance figures are **not** claimed without runtime verification.

## Demo & screenshots

<!-- Optional future addition: replace this comment with a link to a real live demo and a short product walkthrough GIF. -->

**Financial dashboard** — overview of historical spending and reporting.

<p align="center"><img src="app/assets/images/dashboard_image.png" alt="Subscription Tracker financial dashboard" width="560"></p>

**Subscription management** — manage billing records and their status.

<p align="center"><img src="app/assets/images/subscription_image.png" alt="Subscription management screen" width="560"></p>

<details>
<summary><strong>More product screenshots</strong> (click to expand)</summary>

<br>

| Expense history | Purchased items |
|:---:|:---:|
| <img src="app/assets/images/history_image.png" alt="Expense history" width="260"> | <img src="app/assets/images/items_image.png" alt="Purchased items" width="260"> |

| User management | Preferences |
|:---:|:---:|
| <img src="app/assets/images/users_image.png" alt="User management" width="260"> | <img src="app/assets/images/preferences_image.png" alt="Preferences" width="260"> |

**Notifications**

<img src="app/assets/images/notification_image.png" alt="Notification interface" width="340">

</details>

**Walkthrough GIF:** _To be added after recording an actual application session._

## Key features

| Capability | What it enables |
| --- | --- |
| **Subscription lifecycle** | Create, edit, delete, suspend, and track recurring subscriptions, including monthly/yearly and fixed/variable billing models. |
| **Financial dashboard** | Inspect monthly expenses, spending trends, and chart-based summaries instead of comparing raw records manually. |
| **Currency-aware reporting** | Normalize subscription amounts into a RON reporting baseline for meaningful aggregation across currencies and billing intervals. |
| **Renewal workflows** | Represent renewal dates and fixed/variable renewal behavior, with supporting mailer and notification logic. |
| **Historical accountability** | Preserve price-history records, expense periods, and model change history rather than losing context when records change. |
| **Multi-user access** | Authenticate users, manage sessions and password resets, and distinguish admin, contributor, and viewer roles. |
| **Shared subscriptions** | Associate multiple users with subscriptions through a dedicated join model. |
| **Search & export** | Filter records and export subscription/expense data to CSV. |
| **Purchased-item tracking** | Maintain additional purchased-item records with descriptive and purchase-related fields. |

## Tech stack

| Layer | Technologies | Why they fit |
| --- | --- | --- |
| **Backend** | Ruby 3.3.8, Rails 8 | Convention-driven MVC, Active Record, server-side business rules. |
| **Persistence** | SQLite | Simple relational storage for the current application scope. |
| **Frontend** | ERB, Tailwind CSS 4, Flowbite | Server-rendered UI with reusable styling. |
| **Interactivity** | Hotwire (Turbo/Stimulus), JavaScript | Progressive interactivity without a separate SPA backend. |
| **Reporting** | Chartkick, Chart.js, Groupdate | Visualizing and grouping time-series spending data. |
| **Integrations** | Frankfurter API; additional ExchangeRate-API client | Currency conversion and cross-rate lookup. |
| **Query & audit** | Ransack, PaperTrail | Filtering and tracking record changes. |
| **Jobs & mail** | Active Job, Solid Queue, Action Mailer | Infrastructure for asynchronous work and notification delivery. |
| **Quality & operations** | RSpec, Rails tests, RuboCop, Brakeman, GitHub Actions, Docker, Kamal | Test, analyze, and package the application. |

## Architecture & data flow

The application follows **Rails MVC** with dedicated service objects for exchange rates and reporting. Controllers coordinate HTTP requests, Active Record models encapsulate persistence and domain behavior, and views render the UI. External integration logic is separated into services rather than embedded throughout controllers.

```text
Browser (ERB + Tailwind + Turbo/Stimulus)
                   |
                   v
            Rails controllers
              /         \
             v           v
    Active Record       Services
       models        /          \
         |      Currency       Reporting
         v      conversion      data
       SQLite       |
                    v
              External FX API

Related infrastructure: Action Mailer / Active Job / caching
```

**Selected domain relationships**

```text
User 1 ---- * Subscriber * ---- 1 Subscription
User 1 ---- * Session               |
                                     +---- * PriceHistory
MonthlyExpense 1 ---- * Expense
Item (purchased-item records)
```

The `Subscriber` join model expresses a many-to-many association between users and subscriptions. `MonthlyExpense` groups expense entries by period; `PriceHistory` records changes associated with subscriptions. The application also uses PaperTrail on multiple models for version history.

**Where to inspect the implementation**

- [`app/models/subscription.rb`](app/models/subscription.rb) — billing and renewal business rules.
- [`app/services/currency_converter.rb`](app/services/currency_converter.rb) — exchange-rate retrieval and caching.
- [`app/services/currency_api_client.rb`](app/services/currency_api_client.rb) — alternate exchange-rate integration.
- [`app/models/monthly_expense.rb`](app/models/monthly_expense.rb) and [`app/models/expense.rb`](app/models/expense.rb) — expense history.
- [`app/models/user.rb`](app/models/user.rb), [`app/models/subscriber.rb`](app/models/subscriber.rb) — users and subscription associations.
- [`app/controllers/concerns/authentication.rb`](app/controllers/concerns/authentication.rb) — session-based authentication flow.
- [`.github/workflows/ci.yml`](.github/workflows/ci.yml) — automated quality checks.

## Engineering deep dive — implementation walkthroughs

The examples below are **short excerpts from the actual repository**, not pseudocode. They illustrate design choices and make it easier to review the implementation in context.

### Procedure A — Normalize recurring charges for comparable reporting

**Input:** a subscription price, its billing interval, and its currency. **Output:** `base_cost`, a monthly equivalent in RON. The model performs the normalization before validation, so downstream reporting works with a comparable amount.

Source: [`app/models/subscription.rb`](app/models/subscription.rb)

```ruby
before_validation :convert_monthly, unless: -> { skip_conversion }

def convert_monthly
  case self.plan_type
  when "yearly"
    self.base_cost = self.cost.to_f / 12
    self.base_cost = CurrencyConverter.convert(self.base_cost, self.currency, "RON")
  when "monthly"
    self.base_cost = CurrencyConverter.convert(self.cost, self.currency, "RON")
  end
end
```

**Example:** an annual subscription costing 120 EUR becomes a monthly equivalent of 10 EUR *before* conversion to RON. The actual RON amount depends on the rate returned by the external service. This is a **reporting normalization**, not a claim that 10 EUR is actually charged every month.

**Trade-off:** the current implementation uses a conversion service tied to the current date. Historical financial reports would benefit from storing the conversion rate and its effective date alongside each recorded expense.

### Procedure B — Make exchange-rate retrieval resilient

The conversion layer is deliberately separate from the Active Record model. It standardizes currency codes, skips same-currency lookups, caches a daily rate, and returns `nil` when a usable rate is unavailable.

Source: [`app/services/currency_converter.rb`](app/services/currency_converter.rb)

```ruby
CACHE_TTL = 24.hours

cache_key = "currency_rate_#{from}_to_#{to}_#{date_str}"

rate = Rails.cache.fetch(cache_key, expires_in: CACHE_TTL) do
  fetch_rate(from, to, date)
end

unless rate
  Rails.logger.warn("CurrencyConverter: missing rate for #{from} -> #{to} on #{date_str}")
  return nil
end
```

The same service uses `Net::HTTP` with a five-second read timeout and checks for successful HTTP responses before parsing JSON. **Failure handling is part of the contract**: the model and reporting layers must account for a missing rate rather than silently treating a failed conversion as zero.

**Why this matters:** remote dependencies should not force repeated requests for the same data or leak HTTP details throughout the codebase.

### Procedure C — Process fixed and variable renewals differently

The application has different renewal paths for subscriptions with known prices and those requiring an updated amount.

Source: [`app/models/subscription.rb`](app/models/subscription.rb)

```ruby
def self.renew_subscription
  where("expires_on = ?", Date.current).find_each do |subscription|
    if subscription.typology == "fixed" && subscription.status == true
      MonthlyExpense.update_price(subscription)
      subscription.renew!
    elsif subscription.typology == "variable"
      subscription.price_renewal
    end
  end
end
```

**Fixed-price path:** record the relevant cost and advance the renewal date. **Variable-price path:** initiate a price-renewal email workflow for users with appropriate roles. The model also includes a separate notification path for upcoming expirations.

**Operational caveat:** these methods are present in the code; recurring execution depends on how they are scheduled in a running environment. A deployed scheduler and successful delivery have not been verified from the source archive.

### Procedure D — Preserve historical context

The system separates current subscription records from monthly expense snapshots and price history. For example, when a subscription cost changes, a model callback creates a new price-history entry:

Source: [`app/models/subscription.rb`](app/models/subscription.rb)

```ruby
def record_price_change
  if saved_change_to_cost?
    self.price_histories.create!(
      price: cost,
      recorded_on: Date.today,
      user_observation: user_observation || "none"
    )
  end
end
```

This enables a different question from a normal CRUD app: **what changed over time?** PaperTrail also supplies model versioning for selected records. An improvement worth investigating is whether every history write should be protected by a single transaction and whether concurrent renewals can create duplicates.

### Procedure E — Model access and subscription ownership

Source: [`app/models/user.rb`](app/models/user.rb)

```ruby
has_secure_password
has_many :sessions, dependent: :destroy
has_many :subscribers, dependent: :destroy
has_many :subscriptions, through: :subscribers
```

A dedicated `Subscriber` join model allows users and subscriptions to have a many-to-many relationship. Roles distinguish administrators, contributors, and viewers. This design is a foundation for permissions, but **complete controller-level authorization coverage must be reviewed separately**.

## Operational workflows

| Workflow | Entry point | Data / side effect | Review consideration |
| --- | --- | --- | --- |
| Create subscription | Subscription controller + model | Validates fields; calculates monthly base cost; triggers history/expense callbacks | Currency API failures and callback ordering |
| Record monthly expense | `MonthlyExpense.update_price` | Adds an expense to the current month if a matching name is not already present | Name-based deduplication may not be sufficient for all cases |
| Renew fixed subscription | `Subscription.renew_subscription` | Updates expense data and advances renewal date | Scheduling and idempotency |
| Request variable price | `Subscription#price_renewal` | Enqueues renewal-price email to permitted users | Delivery and retry behavior |
| Notify before expiry | `Subscription.subscription_expiring` | Queues emails to subscription users | Scheduler setup and repeated notifications |
| Inspect changes | PaperTrail and price history | Exposes prior versions and price changes | Access control and audit retention |
| Export data | Subscription / expense export routes | Produces CSV data | Sensitive fields and export permissions |

These workflows describe **implemented code paths**, not verified production operations.

## Technical challenges & solutions

### 1. Comparing monthly, yearly, and foreign-currency costs

**Challenge.** Raw prices cannot be summed meaningfully when one subscription is annual, another monthly, and another denominated in a foreign currency.

**Implementation.** The `Subscription` model computes a normalized monthly cost: annual values are divided by 12, and values are converted to a common RON reporting baseline through a dedicated currency service. Reporting can then aggregate comparable amounts.

**Engineering takeaway.** Put financial normalization in a reusable domain path rather than duplicating calculations across views and charts. **Boundary to understand:** exchange-rate selection and historical conversion policies affect the interpretation of financial reports.

### 2. Integrating exchange-rate APIs without coupling the whole application to the network

**Challenge.** An external rate service can be slow, unavailable, or called repeatedly for the same currencies.

**Implementation.** `CurrencyConverter` requests rates from Frankfurter, normalizes currency codes, caches lookups for **24 hours**, uses an HTTP read timeout, and handles unavailable rates by returning `nil`. The repository also includes a separate `CurrencyApiClient` supporting API-key-based rate retrieval.

**Engineering takeaway.** Treat network failures as part of the application contract. The calling code must decide how to handle an unavailable conversion rather than assuming every request succeeds.

### 3. Modeling recurring subscriptions and their history

**Challenge.** Subscription state changes over time. Renewal schedules, variable pricing, and past expenses should not be conflated with the current subscription record.

**Implementation.** The domain distinguishes fixed and variable billing and provides renewal logic. Separate `MonthlyExpense`, `Expense`, and `PriceHistory` models preserve financial history, while PaperTrail supports version tracking for selected records.

**Engineering takeaway.** Model current state and historical events deliberately: editing today's subscription should not erase the ability to inspect earlier spending.

### 4. Supporting multiple users with different permissions

**Challenge.** An application with several users needs more than a login page: privileged actions and subscription associations must be represented explicitly.

**Implementation.** Rails password authentication (`has_secure_password`), sessions, and password reset are present. The application defines **admin**, **contributor**, and **viewer** roles and connects users to subscriptions through `Subscriber`.

**Engineering takeaway.** Authorization is a cross-cutting concern. A future hardening step is to systematically test permissions across every controller action, not just hide controls in the UI.

### 5. Moving beyond a single happy-path workflow

**Challenge.** Financial applications need reproducible tests and checks for code quality, dependencies, and security-sensitive Rails patterns.

**Implementation.** The repository includes RSpec and Rails test suites, plus a GitHub Actions workflow configured for tests, linting, security scanning, and JavaScript dependency auditing. The archive contains **24 Ruby test/spec files**; that is a file count, not a coverage or pass-rate claim.

**Engineering takeaway.** Automated checks make changes safer, but a configured CI workflow is not the same as verified passing CI. Results should be checked before claiming readiness.

## Getting started

### Prerequisites

- Git
- **Ruby 3.3.8** (specified in `.ruby-version`)
- Bundler
- Node.js and **Yarn** (used by `Procfile.dev`)
- SQLite and any native development dependencies required by your OS

### 1. Clone and install

```bash
git clone https://github.com/SebyChi/Subscription_tracker.git
cd Subscription_tracker
bundle install
yarn install
```

### 2. Configure environment variables

The Frankfurter-based converter does not require an API key. The separate `CurrencyApiClient` uses `EXCHANGE_API_KEY` (or Rails credentials) **when that client is invoked**.

An illustrative **`.env.example`** for documenting the optional variable is:

```dotenv
# Optional: only needed for functionality using CurrencyApiClient
EXCHANGE_API_KEY=replace_with_your_own_key
```

> **Important:** This is an example of configuration values, **not** a claim that the repository automatically loads `.env` files. Export the variable through your shell or configure Rails credentials according to your environment. Never commit actual API keys or decrypted credentials.

Example for macOS/Linux:

```bash
export EXCHANGE_API_KEY="your_key_here"
```

### 3. Prepare the database

```bash
bin/rails db:prepare
```

### 4. Run the development application

```bash
bin/dev
```

`Procfile.dev` starts the Rails server, JavaScript/CSS watch processes, and jobs process. Open **http://localhost:3000**.

> These steps follow the repository configuration but have not been verified on a clean machine as part of this README review.

## Testing, quality & security

```bash
# RSpec
bundle exec rspec

# Rails tests
bin/rails test

# Rails system tests
bin/rails test:system

# Ruby linting
bin/rubocop

# Rails static security analysis
bin/brakeman
```

GitHub Actions defines pull-request checks for Rails tests, linting, security analysis, and JavaScript dependencies. See [CI configuration](.github/workflows/ci.yml).

**Security scope:** the code includes password hashing support through Rails authentication and role-aware workflows. This README does **not** claim a penetration test, complete authorization audit, or production certification. Renewal/notification routines exist in source, but the production recurring schedules in `config/recurring.yml` are commented out; automatic production execution is therefore **not asserted**.

## Code navigation for reviewers

| If you want to review... | Start here |
| --- | --- |
| Recurrence and cost calculations | [`app/models/subscription.rb`](app/models/subscription.rb) |
| Expense accumulation | [`app/models/monthly_expense.rb`](app/models/monthly_expense.rb) |
| External FX integration | [`app/services/currency_converter.rb`](app/services/currency_converter.rb) |
| Authentication and permissions foundation | [`app/models/user.rb`](app/models/user.rb), [`app/controllers/concerns/authentication.rb`](app/controllers/concerns/authentication.rb) |
| Routes and exposed actions | [`config/routes.rb`](config/routes.rb) |
| CI checks | [`.github/workflows/ci.yml`](.github/workflows/ci.yml) |
| Automated specifications | [`spec/`](spec/) and [`test/`](test/) |

## Future improvements

1. **Production-ready renewal automation:** validate scheduling, retries, failure reporting, and notification delivery end-to-end before enabling recurring jobs.
2. **Stronger verification:** expand tests around FX API failures, date boundaries, role permissions, and financial calculations; publish coverage and CI status only after measuring them.
3. **Operational scalability:** profile reporting queries as data grows, document backup/restore procedures, and publish a reproducible demo deployment with monitoring.

## Author

**SebyChi** — [GitHub](https://github.com/SebyChi)  
Project repository: [Subscription_tracker](https://github.com/SebyChi/Subscription_tracker)

---

<div align="center"><sub>Built to practice full-stack engineering through real financial workflows, data modeling, external integrations, and maintainable Rails architecture.</sub></div>
