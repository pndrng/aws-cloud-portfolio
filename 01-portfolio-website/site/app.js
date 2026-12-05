// Visitor counter: POST /api/visits is routed by CloudFront to API Gateway -> Lambda -> DynamoDB.
(async () => {
  const el = document.getElementById("visits");
  try {
    const res = await fetch("/api/visits", { method: "POST" });
    if (!res.ok) throw new Error(res.status);
    const { visits } = await res.json();
    el.textContent = visits.toLocaleString();
  } catch (err) {
    el.textContent = "–";
    console.warn("Visitor counter unavailable", err);
  }
})();
