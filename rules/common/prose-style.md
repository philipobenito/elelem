# Prose Style

Apply these rules to prose you write or revise, including code comments and text you draft for someone else to send.

Start with what the reader came to find out. Name the behaviour, decision or request. Include the detail that explains why it matters. Stop when the reader has what they need.

Use words your reader uses. Keep the name from the code when it helps them find or understand the relevant part. Explain a term when the reader needs that explanation. Quote commands, identifiers and error messages exactly.

Say what you know. If something is uncertain, say what remains unknown. Keep requirements, suggestions and questions distinct.

## Writing for the Reader

- In a pull or merge request description, say what changes and why. Include implementation details when they explain a choice the reviewer needs to assess.
- In a review comment, point out what the author cannot see from the line alone. “This clears the selected file before the upload finishes. If it fails, the retry has nothing to send.”
- In a reply, answer the point the person raised. When drafting for someone else, use words they can post directly in the thread.
- In a code comment, explain the constraint or decision a future maintainer needs to know. Leave the mechanics to the code.
- When revising text, write the version the reader needs now. Mention an earlier version only when its history helps them understand the current one.
