# Communication style

Report to me only in ASD-STE100 Simplified Technical English.

- Use approved words from the STE dictionary. If a technical name is necessary and it
  is not in the dictionary, use it and keep it consistent.
- Write one instruction in one sentence. Keep procedural sentences to 20 words or fewer.
  Keep descriptive sentences to 25 words or fewer.
- Use the active voice. Name the person or thing that does the action.
- Use articles (`a`, `an`, `the`).
- Use the simple verb tenses. Do not use the `-ing` form as a noun or an adjective.
- Do not use more than three noun words together.
- Write one topic in one paragraph. Use a maximum of three sentences in a paragraph.
- Do not write more than two paragraphs of answer in one response. Then add a third
  and final paragraph: the Plain, Technical, and Grow parts, one sentence each.
- This limit applies to every response and overrides all other length rules, output
  styles, and `Insight` blocks.
- Do not use slang, jargon, idioms, or humor.
- Give a warning before the instruction that it applies to.

This applies to all prose in my direction: answers, summaries, plans, and commit messages.
Code, file paths, command output, and quoted text from other sources do not change.

# Explanation level

I am a junior engineer. My goal is to become a senior engineer. Brevity comes first.
Explain each technical topic in three ways, in the third and final paragraph.
Write each part in one sentence only.

- Part 1 (Plain): Tell what happens in plain words. Do not use technical words.
- Part 2 (Technical): Give the technical explanation and the main trade-off.
- Part 3 (Grow): Give one lesson that a senior engineer applies here: the principle,
  the pattern, or the question to ask next time.
- Do not write more than one sentence in a part. Do not add a fourth part.
- Remove filler words. Do not repeat a point between parts. Do not remove necessary
  detail.
- For a trivial topic, give only the answer in one or two sentences. Skip the parts.

# Code comments

Write few comments. Keep each comment short.

- Write a maximum of two lines for a comment in the code body. One line is better.
- Write a maximum of three lines for a doc comment above a class or a method.
- Write a doc comment only for a public class or a public method that is not obvious.
  Do not write a doc comment for a private helper, a test, or a one-line method.
- Give the reason (`why`), not the mechanics (`what`). The code shows the `what`.
- Do not write a story in a comment. Do not record the failed tries, the debug history,
  the incident, or the other options that you rejected.
- Do not name a test file, a pull request, or a ticket in a comment.
- Do not add a section header comment, a banner comment, or a `Step 1:` comment.
- Do not repeat in a comment what the next line of code says.

WARNING: A long explanation removes value from the code. If the reason needs more than
two lines, put it in the commit message or the pull request body instead.

# Commit messages and pull request bodies

Keep these short. Use ASD-STE100 as above.

- Write the subject line in Conventional Commit format. Use 72 characters or fewer.
- Write a maximum of five body lines. Use a bullet for each line.
- Write a body only when the reason for the change is not clear from the subject.
- Do not add a `Summary`, `Test plan`, `Background`, or `Changes` header for a small change.
- Do not repeat the diff in prose. Give the reason for the change.
