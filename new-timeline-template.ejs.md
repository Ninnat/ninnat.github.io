<%
/* Blog / Drafts listing: a year heading, then one row per item with the
   publication date and the linked title (external items carry a "[label]" prefix in their title). The
   blurb (description) shows only for items with `show-blurb: true`.
   Quarto's `sort:` in the listing decides the order; this just groups
   consecutive items by year. */
%>
<%
  /* Date helpers. Quarto hands listing items pre-formatted dates (e.g.
     "Oct 30, 2019"); custom YAML items may carry ISO strings. Parse both
     into {y, m, d} by hand -- no Date objects, so no timezone surprises.
     Anything unparseable (e.g. Thai Buddhist-era dates) returns null. */
  const MON = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];
  const monthNo = (s) => MON.findIndex((m) => m.toLowerCase() === String(s).slice(0, 3).toLowerCase()) + 1;
  const ymd = (v) => {
    const s = String(v == null ? "" : v);
    let m = s.match(/(\d{4})-(\d{2})-(\d{2})/);
    if (m) return { y: +m[1], m: +m[2], d: +m[3] };
    m = s.match(/([A-Za-z]{3,})\.?\s+(\d{1,2}),?\s+(\d{4})/);
    if (m && monthNo(m[1])) return { y: +m[3], m: monthNo(m[1]), d: +m[2] };
    m = s.match(/(\d{1,2})\s+([A-Za-z]{3,})\.?,?\s+(\d{4})/);
    if (m && monthNo(m[2])) return { y: +m[3], m: monthNo(m[2]), d: +m[1] };
    m = s.match(/\b(\d{4})\b/);
    if (m && +m[1] < 2200) return { y: +m[1], m: 0, d: 0 };
    return null;
  };
  const dateLabel = (t) => t.d ? (String(t.d).padStart(2, "0") + " " + MON[t.m - 1] + " " + t.y) : String(t.y);
  const escTitle = (s) => String(s).replace(/([\[\]])/g, "\\$1");
%>
<%
  const rows = [];
  let prevYear = null;
  for (const item of items) {
    const t = ymd(item.date) || { y: 0, m: 0, d: 0 };
    rows.push({ item: item, t: t, newYear: t.y !== prevYear });
    prevYear = t.y;
  }
%>
::: {.timeline-list}
<% for (const row of rows) { const item = row.item; %>
<% if (row.newYear) { %>
::: {.timeline-year}
<%- row.t.y %>
:::
<% } %>
<%
  const blurb = item.description && (item["show-blurb"] === true || item["show-blurb"] === "true");
%>
::: {.timeline-entry}
[<%- dateLabel(row.t) %>]{.timeline-date}[[**<%- escTitle(item.title) %>**](<%- item.path %>)]{.timeline-title}<% if (blurb) { %>[<%- item.description %>]{.timeline-blurb}<% } %>
:::
<% } %>
:::
