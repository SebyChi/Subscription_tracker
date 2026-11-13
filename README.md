<div align="center">

# Subscription Tracker

### Know what you pay. Understand where it goes. Stay ahead of renewals.

**A full-stack Ruby on Rails application for managing recurring subscriptions, tracking expenses, and turning billing data into actionable insights.**

[![Rails](https://img.shields.io/badge/Rails-8-CC0000?logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
[![Ruby](https://img.shields.io/badge/Ruby-3.3.8-CC342D?logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![SQLite](https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white)](https://sqlite.org/)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-4-06B6D4?logo=tailwindcss&logoColor=white)](https://tailwindcss.com/)
[![CI](https://img.shields.io/badge/CI-GitHub_Actions-2088FF?logo=githubactions&logoColor=white)](.github/workflows/ci.yml)

**[Explore Features](#features-at-a-glance) · [See Screenshots](#product-walkthrough) · [Technical Architecture](#technical-architecture) · [Run Locally](#getting-started)**

</div>

---

## The problem

Subscriptions are easy to start and difficult to monitor. Different billing cycles, currencies, renewal dates, and price changes make it harder to understand recurring commitments over time.

**Subscription Tracker brings these workflows together** in a single application: subscription records, spending history, financial visualizations, renewal logic, and multi-user management. It is also a substantial end-to-end software engineering project built to explore real application concerns—not just CRUD screens.

> **Project scope:** This README documents functionality and design visible in the source code. It does not claim a production deployment, verified uptime, passing test run, or fully operational scheduled tasks.

## Product walkthrough

### 1. Financial dashboard

![Dashboard with spending insights](app/assets/images/dashboard_image.png)

The dashboard draws on stored monthly expense records to present spending over time, giving users a consolidated view rather than requiring them to inspect each subscription individually.

### 2. Subscription management

![Subscription management interface](app/assets/images/subscription_image.png)

Create and maintain subscriptions with billing information, categories, renewal dates, and active/suspended status. The subscription area also includes filtering, visual summaries, and CSV export.

### 3. Expense history

![Historical expense records](app/assets/images/history_image.png)

Monthly expense records and individual expense entries preserve a historical view of spending, supporting comparisons beyond the current subscription list.

<details>
<summary><strong>More application screenshots</strong></summary>

**Purchased items**

![Purchased items interface](app/assets/images/items_image.png)

**User management**

![User management interface](app/assets/images/users_image.png)

**Preferences**

![User preferences](app/assets/images/preferences_image.png)

**Notifications interface**

![Notifications interface](app/assets/images/notification_image.png)

</details>

## Features at a glance

| Area | Implemented capabilities |
| --- | --- |
| **Subscriptions** | Create, edit, view and delete records; monthly/yearly plans; fixed/variable billing; status toggling; renewal dates |
| **Financial reporting** | Monthly expense aggregation, spending charts, category breakdowns, historical expense records |
| **Currency handling** | Conversion to a RON reporting baseline; 24-hour cached exchange-rate lookups; annual cost normalization |
| **Price tracking** | Subscription price-history records and change history via PaperTrail |
| **Accounts and roles** | Password-based authentication, sessions, password reset, admin/contributor/viewer roles |
| **Collaboration** | User-to-subscription associations through subscriber records |
| **Inventory** | Purchased-item records with value, category, purchase date and serial number |
| **Data operations** | Filtering/search via Ransack and CSV export for subscriptions and expenses |
| **Renewal workflows** | Logic for fixed-price renewal, variable-price review, expiration alerts and mailer delivery |
| **Quality tooling** | RSpec/Rails test suites, CI workflow, RuboCop and Brakeman |

## Engineering highlights

### Financial normalization across billing cycles

A yearly subscription cannot be compared directly with a monthly one. The `Subscription` model calculates a normalized monthly `base_cost`: annual costs are divided by 12, then converted into the application's RON reporting baseline. Monthly plans are converted directly. This creates a consistent basis for aggregated reporting.

**Relevant implementation:** `app/models/subscription.rb` (`convert_monthly`), `app/services/currency_converter.rb`.

### External API integration with caching and failure handling

`CurrencyConverter` requests dated exchange rates from the **Frankfurter API** and caches rates for 24 hours. It normalizes currency codes, avoids unnecessary same-currency requests, sets an HTTP read timeout, and returns `nil` when a rate cannot be retrieved. A separate `CurrencyApiClient` also exists for ExchangeRate-API-based rate retrieval and cross-rate calculation.

**Why it matters:** Financial applications must account for network failures, repeated requests, and differences between display currencies and reporting currencies.

**Relevant implementation:** `app/services/currency_converter.rb`, `app/services/currency_api_client.rb`.

### Subscription lifecycle and historical accounting

The application distinguishes **fixed** from **variable** subscriptions. Renewal logic advances monthly or yearly dates, while variable-price workflows can request price review. `MonthlyExpense` maintains period records and associated `Expense` entries; `PriceHistory` records subscription price changes.

**Relevant implementation:** `app/models/subscription.rb`, `app/models/monthly_expense.rb`, `app/models/price_history.rb`.

> The code defines renewal and notification routines. The included `config/recurring.yml` has its production schedules commented out, so automatic production execution should not be assumed from this repository alone.

### Authorization and collaborative access

Accounts use Rails password authentication (`has_secure_password`) and session records. The application defines **admin**, **contributor**, and **viewer** roles, with role-dependent access to management and editing workflows. Subscriptions and users have a many-to-many relationship through `Subscriber`.

**Relevant implementation:** `app/models/user.rb`, `app/models/subscriber.rb`, `app/controllers/concerns/authentication.rb`, `app/controllers/dashboard_controller.rb`.

### Traceability and audit history

PaperTrail is enabled on several data models, including subscriptions, items, expenses, monthly expense records, and price histories. This provides a basis for inspecting record changes over time rather than treating each edit as an isolated overwrite.

**Relevant implementation:** model declarations and version-related controller routes.

## Technical architecture

The application uses Rails' **Model–View–Controller** structure, with dedicated service classes for external integrations and data preparation.

```text
Browser / Rails views (ERB + Tailwind + Turbo/Stimulus)
                       |
                       v
                Rails controllers
                       |
         +-------------+-------------+
         |                           |
         v                           v
   Active Record models        Service objects
         |                     |             |
         v                     v             v
       SQLite             FX conversion   Chart data
         |
         v
  Expenses / Subscriptions / Users / Items / History

Additional integration: mailers, Active Job, caching, CI
```

### Core domain relationships

```text
User --------< Subscriber >-------- Subscription
 |                                     |
 +-- Sessions                          +-- PriceHistories

MonthlyExpense --------< Expense

Item (independent purchased-item records)
```

The `Subscriber` join model enables multiple users to be associated with subscriptions. Expense records belong to a monthly expense period. Subscription price histories belong to individual subscriptions.

### Repository layout

```text
app/
  controllers/        HTTP actions, access control and workflows
  models/             Domain data, validations and associations
  services/           Currency conversion and reporting data
  mailers/            Password and subscription emails
  javascript/         Stimulus controllers
  views/              Rails-rendered interface
config/                Routes, environment and application settings
db/                    Schema and migrations
spec/                  RSpec tests
test/                  Rails tests
.github/workflows/     Continuous integration
Dockerfile             Container build definition
Procfile.dev           Local multi-process development setup
```

## Technology choices

| Layer | Tools | Role in the application |
| --- | --- | --- |
| Backend | Ruby 3.3.8, Rails 8 | Business logic, routing, MVC, Active Record |
| Database | SQLite | Application persistence |
| UI | ERB, Tailwind CSS 4, Flowbite | Server-rendered views and styling |
| Interactivity | Turbo, Stimulus, JavaScript | Interactive frontend behavior |
| Charts | Chartkick, Chart.js, Groupdate | Spending visualization and time grouping |
| Querying | Ransack | Subscription and item filtering |
| Auditing | PaperTrail | Model change history |
| Background/email | Active Job, Solid Queue, Action Mailer | Async delivery and task infrastructure |
| Quality | Rails tests, RSpec, RuboCop, Brakeman | Testing, style and security checks |
| Operations | GitHub Actions, Docker, Kamal | CI and deployment tooling |

## Getting started

### Requirements

- Git
- **Ruby 3.3.8** (see `.ruby-version`)
- Bundler
- Node.js and **Yarn** (the development Procfile invokes `yarn`)
- SQLite and platform-specific native build dependencies

### Install

```bash
git clone https://github.com/SebyChi/Subscription_tracker.git
cd Subscription_tracker
bundle install
yarn install
bin/rails db:prepare
```

### Configure exchange-rate access

The application contains two exchange-rate integrations:

- `CurrencyConverter` uses the Frankfurter API.
- `CurrencyApiClient` expects an `EXCHANGE_API_KEY` environment variable or Rails credential named `exchange_api_key` when invoked.

For features that call `CurrencyApiClient`, configure the key locally using your environment or Rails credentials. **Never commit real API keys or decrypted credentials.**

### Start the application

```bash
bin/dev
```

`Procfile.dev` launches the Rails server, JavaScript and CSS watchers, and the jobs process. The application should then be available at **http://localhost:3000**.

If `bin/dev` is not executable in your environment, inspect the local script and Foreman setup before running the Procfile manually.

> Installation instructions are based on the repository configuration; they have not been verified in a clean environment during this documentation review.

## Testing and code quality

The repository contains **24 Ruby test/spec files** across `spec/` and `test/` (counted from the supplied archive). This is a file count, **not** a statement of passing tests or coverage percentage.

```bash
# RSpec suite
bundle exec rspec

# Rails unit/integration tests
bin/rails test

# Rails system tests
bin/rails test:system

# Ruby style checks
bin/rubocop

# Rails security static analysis
bin/brakeman
```

The GitHub Actions workflow runs on **pull requests** and defines jobs for Rails security scanning, JavaScript dependency auditing, Ruby linting, and Rails tests. Failed system tests can upload screenshots as CI artifacts.

**CI configuration:** [`.github/workflows/ci.yml`](.github/workflows/ci.yml)

No coverage percentage, benchmark, or green CI status is claimed here without a verified run.

## Security and operational considerations

- Passwords are managed using Rails' `has_secure_password` mechanism.
- Role checks are used for privileged management workflows.
- Active Record validations constrain required fields and numeric values.
- Brakeman and dependency auditing are configured in CI.
- Rails credentials/environment variables are used as configuration sources for the exchange-rate API key.

**Current boundaries:** This repository should not be interpreted as a completed security audit or evidence of production readiness. Authorization consistency, background-job scheduling, data retention, secrets management, and deployment behavior warrant verification before public production use.

## Challenges and lessons represented by the project

This project brings together several concerns that become important as applications grow:

1. **Domain modeling:** representing users, subscriptions, subscriber relationships, expenses, and price changes as connected records.
2. **Financial consistency:** reconciling monthly/yearly billing and multiple currencies for meaningful reporting.
3. **Lifecycle logic:** distinguishing active/suspended subscriptions and fixed/variable renewal behavior.
4. **External dependencies:** handling exchange-rate API calls, caching, timeouts, and missing rates.
5. **Maintainability:** separating HTTP handling, models, and service objects while using automated checks.
6. **Traceability:** recording historical changes and exposing historical financial data.

These are the engineering decisions worth discussing in a technical interview, beyond the framework and library names.

## Future directions

Potential improvements—not claims of existing features:

- Add focused tests for currency conversion failures, renewal boundaries, and role permissions.
- Validate and enable production scheduling for renewal/expiry routines.
- Improve observability for external API failures and asynchronous jobs.
- Document authorization rules and data ownership more formally.
- Measure query performance and optimize reporting as data volume grows.
- Publish a reproducible demo environment and automated deployment instructions.
- Add coverage reporting and performance benchmarks after collecting real results.

## Author

**SebyChi** · [GitHub profile](https://github.com/SebyChi)

Built as a substantial full-stack software engineering and learning project, with an emphasis on backend logic, data modeling, financial workflows, and maintainable Rails development.

---

<div align="center">

**Explore the source:** [Subscription Tracker on GitHub](https://github.com/SebyChi/Subscription_tracker)

</div>
