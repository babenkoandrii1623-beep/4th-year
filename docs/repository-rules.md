# Repository rules

## Branch model

Основна branch: `main`.

Студентські branches:

- `feature/student01-babenko-andrii`
- `feature/student02-kuznietsov-tymofii`
- `feature/student03-voidenko-roman`

## Protection rule для main

Для `main` потрібно встановити такі правила:

- заборонити direct push;
- дозволити merge тільки через Pull Request;
- вимагати мінімум 1 approval перед merge;
- вимагати актуальну branch перед merge;
- заборонити force push;
- заборонити видалення branch `main`.

## Code review

Reviewer перевіряє:

- чи зміни зроблені у правильній branch;
- чи додана тільки директорія відповідного студента;
- чи є `README.md`;
- чи commit message відповідає semantic commit формату;
- чи Pull Request не містить зайвих файлів.

Приклад review comment:

```text
Структура правильна, README.md додано, commit message відповідає semantic commit формату. Approved.
```
