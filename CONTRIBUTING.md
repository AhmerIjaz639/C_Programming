# Contributing

Thank you for helping improve this collection of C and operating-systems lab
examples. Bug reports, documentation fixes, and focused improvements are
welcome.

## Before you start

- Check the existing README files and open issues to see whether the problem
  has already been reported.
- For a significant change, open an issue first to discuss the proposed
  approach.
- Keep changes focused on the relevant task and preserve the educational
  purpose of the examples.

## Reporting bugs

Open a GitHub issue with:

- The task folder and files involved.
- The Linux distribution or WSL version and relevant compiler/tool versions.
- The commands you ran and the complete error or unexpected output.
- The behavior you expected and, when possible, a minimal way to reproduce it.

Do not post credentials, private data, or details of an unpatched security
vulnerability in a public issue. See [SECURITY.md](SECURITY.md) for security
reports.

## Making changes

1. Fork the repository and create a branch for your change.
2. Make the smallest clear change that addresses the issue.
3. Update the relevant task README if the code's behavior, build steps, or
   requirements change.
4. Build and test the affected task on Linux or WSL. Run `make` in its task
   directory when a Makefile is provided; otherwise follow that task's README.
   For a standalone C file, compile with warnings enabled where practical, for
   example: `gcc -Wall -Wextra -o program program.c`.
5. Check the diff for generated binaries, unrelated edits, and accidental
   changes to other tasks.
6. Submit a pull request describing the change, why it is needed, and the
   commands or tests you ran.

## Code and documentation style

- Follow the conventions already used in the task being changed.
- Prefer readable, straightforward C suitable for students learning the
  demonstrated operating-systems concept.
- Check system-call and library-call return values, and explain any
  environment-specific dependencies in the task README.
- Keep documentation accurate, concise, and consistent with the code and build
  instructions.

## Review and licensing

All contributions are subject to maintainer review and may be accepted,
requested for changes, or declined. By submitting a contribution, you confirm
that you have the right to submit it and agree to the contribution terms in
[LICENSE.md](LICENSE.md). The repository's proprietary license remains in
effect; contributing does not grant permission to redistribute the project.

Accepted contributions may be credited in the project, consistent with the
repository's license and existing contributor list.
