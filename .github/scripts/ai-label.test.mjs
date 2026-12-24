import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { test } from "node:test";
import { promisify } from "node:util";

import { labelAction, updateLabel } from "./ai-label.mjs";

for (const answer of [
  "None",
  "none",
  "None.",
  "**None**",
  "`None`",
  "None ",
  "None <!-- hint -->",
]) {
  test(`"${answer}" removes the label`, () => {
    assert.equal(labelAction(`**AI:** ${answer}`), "remove");
  });
}

for (const answer of [
  "Claude Code: wrote the tests",
  "None of the code, but Claude wrote the docs",
  "None да",
  "No",
  "N/A",
]) {
  test(`"${answer}" adds the label`, () => {
    assert.equal(labelAction(`**AI:** ${answer}`), "add");
  });
}

for (const [answer, action] of [
  ["None", "remove"],
  ["Claude Code: wrote the tests", "add"],
]) {
  test(`"${answer}" below the hint gives "${action}"`, () => {
    const description = `**AI:**\n\n<!-- hint -->\n\n${answer}\n\n## Evidence`;
    assert.equal(labelAction(description), action);
  });
}

for (const line of ["**AI**: None", " **AI:** None", "   **AI**: None"]) {
  test(`"${line}" counts as an AI line`, () => {
    assert.equal(labelAction(line), "remove");
  });
}

for (const [name, description] of [
  ["no AI line", "## Summary\n\nFixes a typo."],
  ["nothing after the AI line", "**AI:**"],
  ["only spaces after the AI line", "**AI:**  "],
  ["only the hint", '**AI:** <!-- Which AI tool you used.\nIf none, write "None". -->'],
  ["a hint with no end", "**AI:**\n\n<!-- Which AI tool you used.\nIf none, write \"None\"."],
  ["an unfilled template", "**AI:**\n\n<!-- hint -->\n\n## Evidence\n\nTests pass."],
  ["an empty description", null],
]) {
  test(`${name} changes nothing`, () => {
    assert.equal(labelAction(description), "nothing");
  });
}

test("the first of two AI lines counts", () => {
  const description = "**AI:** None\n\n**AI:** Claude Code: wrote the tests";
  assert.equal(labelAction(description), "remove");
});

test("an AI line in the middle of a sentence is ignored", () => {
  const description = "I changed the **AI:** line.\n\n**AI:** None";
  assert.equal(labelAction(description), "remove");
});

test("an AI line in a code block is ignored", () => {
  const description = "```\n**AI:** None\n```\n\n**AI:** Claude Code: wrote the tests";
  assert.equal(labelAction(description), "add");
});

for (const [name, block] of [
  ["a block with spaces before its closing line", "```\nnpm test\n  ```"],
  ["code that opens and closes on one line", "```npm test```"],
  ["an example in a ~~~ block", "~~~\n**AI:** None\n~~~"],
  ["an example in a block with four backticks", "````\n```\n**AI:** None\n```\n````"],
  ["an example in a block under a bullet", "- Example:\n  ```\n  **AI:** None\n  ```"],
]) {
  test(`${name} doesn't hide or replace the answer`, () => {
    const evidence = "## Evidence\n\n```\nTests pass.\n```";
    assert.equal(labelAction(`${block}\n\n**AI:** Claude\n\n${evidence}`), "add");
  });
}

const API = "https://api.github.com/repos/owner/repo";

// Stands in for GitHub: returns this PR, and records the changes it's asked to make.
function fakeGitHub(pr) {
  const changes = [];
  async function fetch(url, { method, body }) {
    if (method === "GET") assert.equal(url, `${API}/pulls/7`);
    else changes.push([method, url, body]);
    return Response.json(pr);
  }
  return { changes, fetch };
}

const ADD = ["POST", `${API}/issues/7/labels`, '{"labels":["bot:ai-assisted"]}'];
const REMOVE = ["DELETE", `${API}/issues/7/labels/bot%3Aai-assisted`, undefined];

for (const [name, body, labels, expected] of [
  ["adds the label", "**AI:** Claude", ["enhancement"], [ADD]],
  ["removes the label", "**AI:** None", ["bot:ai-assisted"], [REMOVE]],
  ["doesn't add a label that's already on", "**AI:** Claude", ["bot:ai-assisted"], []],
  ["doesn't remove a label that isn't on", "**AI:** None", ["enhancement"], []],
  ["keeps the label when the line is empty", "**AI:**", ["bot:ai-assisted"], []],
]) {
  test(`on GitHub, ${name}`, async () => {
    const github = fakeGitHub({ body, labels: labels.map((name) => ({ name })) });
    await updateLabel({ repo: "owner/repo", number: 7, token: "x", fetch: github.fetch });
    assert.deepEqual(github.changes, expected);
  });
}

test("on GitHub, a request gives up after 30 seconds", async (t) => {
  const timeout = t.mock.method(AbortSignal, "timeout", () => AbortSignal.abort());
  const fetch = async (url, { signal }) => signal.throwIfAborted();
  const update = updateLabel({ repo: "owner/repo", number: 7, token: "x", fetch });
  await assert.rejects(update, { name: "AbortError" });
  assert.deepEqual(timeout.mock.calls[0].arguments, [30_000]);
});

test("a failure shows a warning, but still passes", async () => {
  const refuse = "globalThis.fetch = async () => new Response('', { status: 403 })";
  const { stdout } = await promisify(execFile)(
    process.execPath,
    ["--import", `data:text/javascript,${refuse}`, `${import.meta.dirname}/ai-label.mjs`],
    { env: { GH_REPO: "owner/repo", PR_NUMBER: "7", GH_TOKEN: "x" } },
  );
  assert.match(stdout, /^::warning::.*GET \/pulls\/7 failed: 403/);
});
