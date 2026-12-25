/* visitor counter: real visits only, one per browser per day (database side: _src/visits.sql) */
(function(){
const cfg = __VISITS__;
const box = document.getElementById('visits');
if (location.hostname !== 'iqbait.com' || navigator.webdriver) return;
const today = new Intl.DateTimeFormat('en-CA', {timeZone: 'Asia/Baghdad'}).format(new Date());
const inner = document.referrer.startsWith(location.origin + '/');
/* when the browser blocks storage, count only the page the visitor arrived on */
let counted = inner;
try { counted = localStorage.getItem('visitDay') === today; } catch (e) {}
if (counted && !box) return;
const source = new URLSearchParams(location.search).get('utm_source') || (inner ? '' : document.referrer.split('/')[2]) || '';
window.addEventListener('load', () => {
fetch(cfg.url + '/rest/v1/rpc/' + (counted ? 'visit_counts' : 'log_visit'), {
method: 'POST',
headers: {apikey: cfg.key, 'Content-Type': 'application/json'},
body: JSON.stringify(counted ? {} : {p_path: location.pathname, p_source: source})
}).then(r => r.ok ? r.json() : Promise.reject(r.status)).then(n => {
if (!counted) try { localStorage.setItem('visitDay', today); } catch (e) {}
/* iqbait.com/#visits shows the numbers to the owner before the public threshold is reached */
const owner = location.hash === '#visits';
if (!box || !n.since || (n.total < cfg.showFrom && !owner)) return;
box.querySelectorAll('[data-n]').forEach(el => { el.textContent = n[el.dataset.n].toLocaleString('en-US'); });
const month = new Intl.DateTimeFormat(box.dataset.intl, {month: 'long', year: 'numeric', timeZone: 'UTC'}).format(new Date(n.since));
box.querySelectorAll('[data-since]').forEach(el => { el.textContent = el.dataset.since.replace('{date}', month); });
box.hidden = false;
if (owner) box.scrollIntoView({block: 'center'});
}).catch(() => {});
});
})();
