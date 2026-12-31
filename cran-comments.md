## Submission

This is a new submission.

## Test environments

* Local: Ubuntu 24.04, R 4.6.2
* GitHub Actions: Ubuntu (R devel, release and oldrel-1), Windows (release)
  and macOS (release)
* win-builder: pending, to be completed before submission

## R CMD check results

0 errors | 0 warnings | 0 notes, apart from the note expected for a new
submission.

## Comments

* The methods are described in Gower (1971) <doi:10.2307/2528823> and
  Kirkpatrick, Gelatt and Vecchi (1983) <doi:10.1126/science.220.4598.671>.
* One example is wrapped in `\donttest{}` because it repeats several
  optimization runs.
* Functions write files only to a path that the user supplies. Examples and
  tests write to `tempdir()` and remove their files.
