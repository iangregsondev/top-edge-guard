const LABEL = "bot:ai-assisted";

// "None" on its own, ignoring capitals and any punctuation or formatting around it.
const NONE = /^[^\p{L}\p{N}]*none[^\p{L}\p{N}]*$/iu;

// Decides what to do with a PR's `bot:ai-assisted` label, from its description.
// Returns "add", "remove" or "nothing".
export function labelAction(description) {
  // GitHub sends null for an empty description. Code blocks can show an example of
  // the line, and hints are HTML comments, so neither can hold the answer.
  // A code block ends at a line with at least as many ` or ~ as the line that opened it.
  // A hint with no end hides everything after it, as it does on GitHub.
  const text = (description ?? "")
    .replace(/^ *(`{3,}|~{3,})[^`\n]*\n.*?^ *\1[`~]* *$/gms, "")
    .replace(/<!--.*?(-->|$)/gs, "");
  // `**AI**:` and up to 3 spaces before the line look the same on GitHub, so they count.
  // The answer can be on a line below, but a heading starts the next section.
  const answer = text.match(/^ {0,3}\*\*AI(?::\*\*|\*\*:)\s*(?!#+ )(\S.*)/m)?.[1];
  if (answer === undefined) return "nothing";

  return NONE.test(answer) ? "remove" : "add";
}

// Reads the PR's current description, then adds or removes the label if needed.
// Tests pass in their own `fetch`, so they never contact GitHub.
export async function updateLabel({ repo, number, token, fetch = globalThis.fetch }) {
  async function github(method, path, body) {
    const response = await fetch(`https://api.github.com/repos/${repo}${path}`, {
      method,
      headers: { Authorization: `Bearer ${token}` },
      body: JSON.stringify(body),
      signal: AbortSignal.timeout(30_000),
    });
    if (!response.ok) throw new Error(`${method} ${path} failed: ${response.status}`);
    return response.json();
  }

  const pr = await github("GET", `/pulls/${number}`);
  const hasLabel = pr.labels.some((label) => label.name === LABEL);
  const action = labelAction(pr.body);

  if (action === "add" && !hasLabel) {
    await github("POST", `/issues/${number}/labels`, { labels: [LABEL] });
  }
  if (action === "remove" && hasLabel) {
    await github("DELETE", `/issues/${number}/labels/${encodeURIComponent(LABEL)}`);
  }
}

// Runs only when a workflow starts this file, not when the tests import it.
if (process.argv[1] === import.meta.filename) {
  const { GH_REPO: repo, PR_NUMBER: number, GH_TOKEN: token } = process.env;
  try {
    await updateLabel({ repo, number, token });
  } catch (error) {
    // The label is only information, so a problem here must never fail the PR.
    console.log(
      `::warning::Couldn't update the ${LABEL} label: ${error.message}. A maintainer can press Re-run, or edit the PR description to try again.`,
    );
  }
}
