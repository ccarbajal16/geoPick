## Submission

This is a new submission.

## Test environments

* Local: Ubuntu 24.04, R 4.6.2
* GitHub Actions: Ubuntu (R devel, release and oldrel-1), Windows (release)
  and macOS (release)
* win-builder: Windows Server 2022 (R devel)

## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.
* The words reported as possibly misspelled in DESCRIPTION (Gelatt, Gower and
  Vecchi) are the surnames of the authors of the cited methods.

## Comments

* The methods are described in Gower (1971) <doi:10.2307/2528823> and
  Kirkpatrick, Gelatt and Vecchi (1983) <doi:10.1126/science.220.4598.671>.
* One example is wrapped in `\donttest{}` because it repeats several
  optimization runs.
* Functions write files only to a path that the user supplies. Examples and
  tests write to `tempdir()` and remove their files.
