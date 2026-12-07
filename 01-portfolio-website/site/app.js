// Visitor counter: POST /api/visits is routed by CloudFront to API Gateway -> Lambda -> DynamoDB.
(async () => {
  const el = document.getElementById("visits");
  const wrap = document.getElementById("visits-wrap");
  try {
    const res = await fetch("/api/visits", { method: "POST" });
    if (!res.ok) throw new Error(res.status);
    const { visits } = await res.json();
    el.textContent = visits.toLocaleString();
    wrap.hidden = false;
  } catch (err) {
    // The counter API only exists behind CloudFront; elsewhere it stays hidden.
    console.warn("Visitor counter unavailable", err);
  }
})();
