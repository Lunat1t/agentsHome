## Part 1 data · what ran, when

Every step saves dated rows (date, brand, channel, what, link, views) so steps 9-12 can count them.

### 1 · Brand map — ~$0.01
- `treg.web.extract` on home, where-to-buy, rewards, holiday/gift page, FAQ (look for
  HOLIDAY_TERMS, "sale", "early access", "price match").
- Official handles linked from the site. Retail map: own site, Amazon (official store or
  resellers), TikTok Shop, Walmart, key retailers.
- Product line-up: model names from the nav and best-sellers. Shopify store →
  `crawl4ai.shopify.store.products` {"store","limit":250}; count tags that name a promo or an
  exclusion (sale, bfcm, early-access, exclude, gwp, bundle).

### 2 · Paid ads — ~$0.15
- **Meta, every ad, both seasons.** pageId from
  `scrapecreators.x.v1-facebook-adlibrary-search-companies` {"query":BRAND}. Then page
  `anyapi.facebook.company_ads` {pageId, country, status ALL, startDate, endDate, sortBy recent}
  with a `jq` query that returns only id, start day and end day per ad plus nextCursor, until
  nextCursor is empty. Check the row count against the library total. Take ad copy and format
  from one fuller first page. Cursors expire between sessions: restart from page one. No ads for
  the country → try companyName, then say "none found in the <country> library".
- **Google.** `spyfu.google.domain.overview` {"domain","pastNMonths":14} → monthly budget
  (estimate); `spyfu.google.domain.ad_history` {"domain","keywordFilter":HOLIDAY_TERMS} → holiday
  copy and keywords bought, including rivals' names; `adyntel.google.ads.transparency` for now.
- **TikTok.** `adyntel.tiktok-ads.library.search.company` {"company_domain","influencer_ads":true}.
- Keep per ad: start, end, network, format, offer in the copy, landing page, and whether it runs
  from a creator's page (a partnership ad, also a collab).

### 3 · Social media collabs — ~$0.15
- **Search wide.** `scrapecreators.tiktok.search.videos`, date_posted last-3-months, no trim (so
  results save to files), for: BRAND + each HOLIDAY_TERM, "tiktok shop", "deal", "code",
  "gifted", "partner", "haul", and one search per product name. 10+ searches a brand, page 2
  (cursor 30) on the main ones. Also `tikhub.x.instagram-v2-fetch-user-tagged-posts`,
  `scrapecreators.x.v1-instagram-search-hashtag`, `treg.youtube.search.videos`.
- **Clean.** Keep the report's country (`region`), drop the brand's own accounts, dedupe by
  video id, keep posts inside the window.
- **Label each post** from the raw item: paid (`is_paid_partnership`,
  `branded_content_accounts`, #ad, #partner) | gifted/PR | TikTok Shop affiliate (a shop anchor,
  or "Creator earns commission") | link/code | run as an ad. Tier by followers: under 10k,
  10-100k, 100-500k, 500k-1M, 1M+.
- **Flag dupes**: the cart product doesn't carry the brand or model name, or the caption says
  dupe / "$X vs $Y". Count them apart from real collabs.
- No platform lists every collab: the method note says how many searches ran and which platforms.

### 4 · Owned social — ~$0.05
- Pull each handle back to the start of the window, both seasons where dates allow (X:
  `anyapi.x.search.posts` with from:HANDLE since: until:; IG and TikTok: page back by cursor).
- Tag every post: holiday | offer (%, sale, code, gift) | launch | none. Record which product
  each post shows. Owned posts are read for the offer calendar and products, not ranked.

### 5 · Site, offers and email — ~$0.05
- What the home, holiday and sale pages say now: offer, popups, early access, rewards.
- Email/SMS/loyalty/affiliate tools: `predictleads.companies.technology_detections` (score ≥
  0.9). Launches and news dated in the window: `predictleads.companies.news_events`.

### 6 · Retail and prices — ~$0.05 + $0.03 per snapshot
- Per retailer and marketplace: official store or resellers, the retailer's own event and the
  brand's discount in it, who discounts first.
- 5-10 hero products: own-site price vs list, `serper.google.serp.shopping` {"q":PRODUCT} for
  every merchant (China: `justoneapi.x.taobao-get-item-detail-v5`,
  `justoneapi.x.jd-get-item-price-v1`). Discount depth = 1 - price / list. Note products never
  discounted. Past prices can't be rebuilt: in retro mode use dated ads and posts that quote
  prices, and say so.

### 7 · Search, AI answers and word of mouth — ~$0.17
- **Demand line.** `dataforseo.x.keywords-data-dataforseo-trends-explore-live` [{"keywords":[…],
  "location_code","date_from":day -70,"date_to":day +14 or today}], one call per season, all
  brands in one call (max 5; more → extra calls sharing one anchor term). Pick a term that means
  the brand ("rhode skin", not "rhode"). Express each week as a multiple of the baseline (1× =
  normal). Seasons are on separate scales: compare shape and timing, not height. A spike no move
  explains is "unexplained, check", not credited.
- 3-5 holiday buyer questions → `cloro.ai-search.chatgpt.shopping`: is the brand named.
- What buyers say: comments and searches like "is BRAND having a <holiday> sale"; after the peak,
  reviews about shipping and stock-outs (`crawl4ai.trustpilot.business.reviews`).

## Part 2 data · what it got

### 8 · Sales — ~$0.06 per brand
**Real numbers** (label each with its date and what it is):
- Amazon: `justoneapi.x.amazon-search-products-v1` {"keyword","country"} → "bought in past
  month" (a floor per listing), price, review count, stock hints.
- TikTok Shop: `anyapi.tiktok_shop.search` {"query","country"} → `soldCount` (lifetime) by shop:
  official, authorised resellers, dupes.
- eBay resale: `serpapi.x.ebay-search` → `quantity_sold`.
- Public parent: holiday-quarter sales ÷ full year (25% = an average quarter). Private: "not
  disclosed".
- Store traffic where there are stores: `litescrape.google.maps.popular_times`.

**Periods need two snapshots.** Lifetime and rolling counts become "sold during the holiday" only
as the difference between two dated pulls. In live mode, schedule daily snapshots (sold counts,
reviews, stock, prices) from today to day 0 + 14 and tell the user.

## Compute — no calls

### 9 · Volume per week
One unit = one ad live that week (counted in every week between its start and end), one collab
post, one owned holiday/offer/launch post, one site, retail or PR move. Save `volume_weekly.csv`
(brand, season, week, channel, units, views). Per brand: **prep start** (first unit, weeks before
day 0, which channel), **peak week** and the top channel's share.

### 10 · Estimated spend (always labelled "estimate", with its range)

| Spend | Mid (low - high) |
|---|---|
| Google search ads | SpyFu monthly budget, spread by day |
| Meta / TikTok ads | $150 per live ad per day ($50 - 400) |
| Paid collab post, by followers | <10k $150 (50-300) · 10-100k $750 (250-1,500) · 100-500k $3,000 (1,500-5,000) · 500k-1M $8,000 (5,000-12,000) · 1M+ $20,000 (10,000-50,000) |
| Gifted post | one product at retail |
| Affiliate / TikTok Shop post | views × 0.2% bought (0.06-0.36%) × price × 12% commission (5-20%) + one sample; capped at real sold units × price × commission where sold counts exist |
| Making an owned post | $1,000 ($150 - 3,000) |
| PR event or brand collab | $100,000 ($30,000 - 200,000) |
| Not estimated (say so) | retailer co-op fees, email/SMS sends, staff time |

Refresh the rates with WebSearch (current CPM, creator rate card, commission) and cite them.
Output: spend per week by type, channels ranked by spend, the peak spend week.

### 11 · Estimated sales by channel (low / mid / high, period, trust)

| Channel | How | Trust |
|---|---|---|
| Amazon | units from "bought in past month" × price, per product line; a floor | medium |
| TikTok Shop, real listings | sold counts × price | high |
| TikTok Shop, dupes | units only, own row: "not the brand's revenue" | high |
| Own site | visits (organic clicks + Google budget ÷ category CPC) × category conversion rate × order value | low |
| Social media collabs | views × share who buy × price; a ceiling, checked against real sold units | low |
| Other retail | review growth between snapshots ÷ 1-2% review rate, or "not estimated" | low |

Find the category's conversion rate and CPC with WebSearch and cite them. Totals are for comparing
channels with each other, not the truth; a public brand's total is checked against reported sales.

### 12 · Did it work: six tests, one verdict

| Test | Number | Compared with |
|---|---|---|
| Demand rose | peak-week search ÷ baseline | last year's multiple at the same D-day |
| Reach was cheap | views per estimated dollar, per channel | the brand's other channels |
| Sales rose | units or sales in the holiday window | a normal window (snapshot difference), or holiday-quarter share vs 25% |
| Spend paid back | estimated sales in window ÷ estimated spend in window, as a range (low sales ÷ high spend to high ÷ low) | 1× |
| Price held | discount depth on hero products; new models at full price | list price, last year |
| Demand was kept | real units ÷ (real + dupe units) | — |

Grade each pass / mixed / fail / can't tell yet, with its trust. Verdict:
- **Worked**: sales rose and at least three other tests pass.
- **Didn't work**: sales flat or down, or spend clearly not paid back.
- **Mixed**: anything between; say which tests split.
- **Too early to call**: before day 0 + 14, or no second snapshot. Give the reading "so far" from
  the tests that can already be read and the date the verdict will be final.

Never call success from marketing volume alone: a verdict needs a result number. Then two short
lists, each item tied to a test: what worked, what didn't.

Also from the dated moves (`timeline.csv`): search in the 7 days before a move vs the 8 days from
it; moves under 3 days apart share one lift. Last year vs this year: the same move at the same
D-day, side by side.
