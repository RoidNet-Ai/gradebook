# Gradebook: Teacher Grades

Students, assignments and weighted grades, offline

Records a score against a student and an assignment, weights each assignment by category, and turns the records into a per-student weighted average, a class average and an export. Built for the teacher with five classes and a spreadsheet, not for a school district: no student accounts, no server, no analytics.

- Package: `com.roidnet.gradebook`
- Repo: `gradebook`
- Ads and purchases are wired but inert until their ids exist: an empty id
  means no ad is requested and billing stays unconfigured.

## Build

```
flutter pub get
flutter analyze
flutter test
```
