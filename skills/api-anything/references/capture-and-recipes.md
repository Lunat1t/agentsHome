## Turning a site into an API: intent first

Use this when the user wants a site "as an API", or several operations, rather than one call.

1. **Pin down the intent.** Before capturing anything, you need to know:
   - which questions the user will ask the site;
   - which inputs change between calls, and which stay fixed;
   - which fields they need back;
   - whether the operations only read, whether they need the user's login, and how often they'll run.

   If the request doesn't answer these, ask all your questions in one message, three at most. If it
   does answer them, don't ask.
2. **Propose operations, then wait for approval.** Propose one operation per kind of question, as
   `name(inputs) -> fields`, with the page that shows that data. Also list what you won't cover, such
   as pagination or writes. Example: `searchBooks(query) -> bookId, title, author, rating`,
   `getBook(bookId) -> pages, genres, description`. The user's edits count as approval of the
   edited list.
3. **Outline first; inspect only when needed.** For each approved operation, run
   `api-anything capture <page> --example k=v --outline`. Each of the top candidates then carries
   an `outline`:
   - `json.at` is where the example value sits. `json.extract` and `json.fields` (with sample values)
     become `--extract` and `--pick`.
   - `embedded[].regex` is a ready `--embedded` regex for JSON inside the page, with that JSON's
     `extract` and `fields`. On a detail page, prefer schema.org JSON-LD (`application/ld+json`): it
     stays stable when the site redesigns.
   - `list` is a ready `--html` recipe (`items`, `fields`, `sample`) for a repeated list that holds
     the example.
   - `labels` lists selectors with sample text on a detail page, for `--html '{"items":"body",...}'`.
     A key starting with `all:` is a field that returns every match as a list (genres, tags).
   - `varyingKeys` warns that the path runs through an id that changes with the input: don't extract
     through it, and use another source.

   Use `inspect` only when the outline doesn't answer your question.
4. **Find where the data really comes from.**
   - If `list.count` is lower than the number of results the page shows, or the samples come from
     only the first item, the rest of the list is filled in by script. Look for the JSON request
     instead.
   - A site's own search box often calls a JSON autocomplete endpoint. Capture with
     `--steps '[{"action":"fill","selector":"<search input>","value":"<example>"},{"action":"wait","ms":2000}]'`
     and look for the request that `carries` the value.
   - Ids chain between operations. If `getBook` needs a `bookId`, take the example ids from
     `searchBooks` output. Don't guess them.
5. **Teach and verify each operation** with the loop below. Call each one with an input you didn't
   use as an example, and check that the data matches what the page shows for that input.
6. **Report.** Give a table of `op | inputs | returns | checked with`, plus what isn't covered (other
   pages of results, fields the site doesn't expose, anything that needs login).

Keep exploration cheap. Capture each page type once, read outlines rather than full responses, and
don't capture pages the user didn't ask for.

## Creating an operation: capture, add, call, verify

1. **Capture.** Load the page that shows the data and see which requests it makes:
   ```
   api-anything capture "https://site.com/some/page?q=kittens" --example q=kittens
   ```
   The candidates are ranked, and `carries` lists the example values each request contains. Pick
   the request whose URL or operationName matches the data you want. Add `--outline` to get a
   summary of each top candidate's response (see above) instead of inspecting them one by one. `kind` is the resource type:
   `document` is the page itself. If the output has `blocked`, the site served a bot challenge:
   follow `next` (the user runs `api-anything login <site> --window` and clears it) instead of picking a request. Do the same when
   `next` says the page is a sign-in page (the user logs in) or answered an HTTP error (check the URL).
   "Sign-in page" is said only when the page landed on a login path and shows a sign-in form.
   When `next` adds that the page also shows a sign-in form, go on: a login is needed only if the
   data is missing. If it adds that none of your `--example` values came back, check the values
   first. `pageStatus` is the page's own HTTP error when a request it loaded is still usable.
   - `api-anything inspect <captureId> <id> [--extract a.b] [--pick x,y]` prints a candidate's
     response, with no browser. JSON inside strings (Google's batchexecute payloads, a form's
     `f.req`) is shown decoded. A path or selector that finds nothing fails; `[]` is a real empty
     list (with a `note` when an `--html` items container is on the page and empty).
   - If the page is a single-page app and the data request only fires on in-app navigation, add
     `--soft-from <another page on the site>`: it loads that page first and navigates in-app.
   - If the data is server-rendered, prefer the `document` itself over hunting for an XHR: it has
     no rotating ids. Use `--html` for a list in the markup, or `--embedded '<regex>'` for JSON inside
     a `<script>` (group 1 of the regex marks where the JSON starts). Try recipes with
     `inspect <captureId> <id> --html '...'` before `add`.
2. **Add.** Describe how to make the frontend fire that request. The trigger is a URL template.
   `--steps` adds UI actions after the page loads.
   ```
   api-anything add site search --trigger "https://site.com/search?q={q}" \
     --example q=kittens --example2 q=puppies --pick title,url
   ```
   - Give two different example sets whenever you can. The second run separates params from
     nonces and signatures. Pick example 2 so its answer must differ: it excludes something example
     1 returned (another place, a filter value one of example 1's rows fails). If `add` warns that
     example 2 was answered with example 1's data (`unproven`), the server may ignore that param (it
     goes by a cookie or the IP): add again with an example 2 that should answer differently. If
     the answers still match, tell the user the param may do nothing; `publish` refuses the op.
   - When the site offers a fixed set of values for a param (a picker, a radio group, a service
     method), list all of them with `--enum name=a,b,c`, never only the example's. Bound a number
     with `--min name=n --max name=n`. Never list a value of the user's own account (a saved
     address id).
   - Example values must be at least 3 characters (a second example lifts this, see the next
     point) and distinct from each other, and they must appear in the request. `add` fails if an
     example is not in the chosen request: pick another request rather than dropping the param.
   - A shorter value (a country code, a page number, a small enum) needs both examples, with
     different values: `--example country=US --example2 country=CA`. It is placed only where a
     whole value in the request equals it and becomes the other one in the second run, so a
     `gl=US` that rides on every request is left alone. Given once, a short value is refused.
   - To teach a paged operation, capture two different pages, with the page number as the example:
     ```
     api-anything add site list --trigger "https://site.com/list?q={q}&page={page}" \
       --example q=kittens --example page=2 --example2 q=kittens --example2 page=3
     ```
     Use pages 2 and 3: many sites leave the page number out of the first page's request. Add
     `--paging page` so `ops` shows the op pages and `verify` checks page 3 isn't page 2 again.
   - A list paged by a cursor ("Show more", infinite scroll): capture after clicking "Show more",
     pick the request that loaded page 2, give the cursor it sent as the example, and say where the
     answer holds the next one: `--example after=<cursor> --paging after=data.list.pageInfo.endCursor`.
     `capture` (with `--steps` that click "Show more") lists the two pages it found as `pages`,
     with these flags ready; check them, then add the other `--example` values. When the answer
     gives a next-page URL, not a value, `--paging 'page=meta.next_page~[?&]page=([^&#]*)'` reads
     it out. A call without `after` then gets page 1 and returns `nextPage`. Over MCP,
     `learn_site` with `steps` that click "Show more" learns the paging itself. Propose paging only
     when the user needs more than one page.
   - An op with no args (a feed, a list) needs `--match path=/api/feed` to say which request.
   - If `add` warns that the match is ambiguous, or picks the wrong request, run `capture` again
     and use `add --from <captureId> --pick-request <id>`. A capture holds one run, so a second
     example needs its own: capture the page with those values, then add `--from2 <captureId2>
     --example2 k=v`.
   - A copy of the page's own URL in a request (analytics `page.url`, `?src=`) is not evidence
     that the request reads the arg, so `add` won't learn from it on its own. If the data request
     really takes the page path (a route resolver posting `{"path":"/facebook/react"}`), pick it
     with `--pick-request <id>`: an explicitly picked request counts.
   - `add` refuses to learn a read whose chosen answer carries no data (`{"success":true}`, an
     empty 2xx): that is an analytics beacon. Pick the data request, or learn the page itself
     with `--html`/`--embedded`.
   - For a server-rendered page, use
     `--html '{"items":"ul.results li.result","fields":{"title":"a","url":"a@href"}}'` or
     `--embedded '<regex>'`. Write `items` as `"<container> <item>"` when the results sit in a
     stable container: a results page with the container and no items then reads as `[]`. When
     the no-results page drops the list and shows a message instead, add `"empty":"<css>"` naming
     that message's element to the recipe (`inspect` a capture of such a page to find it).
   - A header that carries a public constant (a web app's shared bearer, the same for every
     visitor) can stay literal with `--public authorization`. Only do this when it is not the user's.
   - Check `preview` in the output: it is what a call returns, judged on the captured response. If
     it is wrong, or a warning says the op fails on the captured response, fix the recipe: run
     `add <site> <op> --from <captureId>` (ids are in `captures`) with the recipe flags
     (`--extract`, `--pick`, `--html`, `--embedded`). That needs no browser and no `--example`:
     the op's stored examples are used, so its params stay (`replaced: true`). If it says the
     capture does not carry them, the capture was made with other values: pass those with `--example`.
   - If `add` refuses because the captured response is a challenge or sign-in page (`blocked`,
     `auth`), or the trigger landed on a sign-in page, nothing was saved and the recipe is not the
     problem: ask the user to run `api-anything login <site>` (with `--window` for a challenge), then add again. A rate limit or a
     server failure: wait a few minutes, then add again.
3. **Call** it with a new value: `api-anything call site search q=otters`. Check that `data` is what
   the user wanted.
4. **Check.** Record one or two checks that would catch a param the server ignores, with values
   the site shows (never the user's own name, address, account id or email: checks are shared):
   ```
   api-anything check site search q=kittens type=video sort=new --expect result --purpose "type=video drops the article in the example; sort=new reorders"
   api-anything check site search q=zzqqxxnothing --expect empty
   ```
   Set every optional param in one `result` check, each value chosen so at least one row the
   example returned fails it while some rows pass. Add an `empty` check (a value nothing matches),
   and an `input` check where the site refuses a value. Then read the check's answer with `call`:
   every row must satisfy every value you set.
5. **Verify.** `api-anything verify site` runs every read op's example and checks: each case is
   `pass`, `fail` or `inconclusive` (a challenge, sign-in, rate limit or server failure: it tested
   nothing; follow its `next`, then verify again). A failing case means the op is broken, or the check
   is wrong: change a check only if the site's own page answers those args the other way. A write is
   never sent: its `preflight` row says what a call would need first (a trigger run, a login, a
   passing readback). Exit 1 is a failing case; exit 2 is inconclusive only.

The `add` output lists `warnings`. Read them. A warning such as "minTier 3" means every call runs
the browser. Verify new arguments there too; the runtime refuses captures whose parameter
positions do not match the requested values. A spec with a detected leftover credential is not saved. `--pick name=path` renames a field, so positional keys
such as `[1][0][1]` become `price`.
