# 4th-year DevOps Course

Спільний репозиторій для практичних робіт з DevOps.

## Практичне завдання 1

Мета завдання: навчитися працювати з одним Git repository через branch, Pull Request, code review, `.gitignore`, issues, tags/releases та semantic commits.

## Структура репозиторію

```text
4th-year/
├── applications/
│   ├── app01/
│   ├── app02/
│   └── app03/
├── ansible/
│   ├── inventories/
│   ├── roles/
│   └── playbooks/
├── terraform/
│   ├── aws/
│   ├── modules/
│   └── environments/
├── kubernetes/
│   ├── namespaces/
│   ├── applications/
│   └── monitoring/
├── vault/
├── networking/
├── docs/
│   └── students/
└── README.md
```

## Студенти

| Номер | Студент | Branch | Директорія |
| --- | --- | --- | --- |
| 1 | Бабенко Андрій | `feature/student01-babenko-andrii` | `docs/students/student01-babenko-andrii/` |
| 2 | Кузнєцов Тимофій | `feature/student02-kuznietsov-tymofii` | `docs/students/student02-kuznietsov-tymofii/` |
| 3 | Войденко Роман | `feature/student03-voidenko-roman` | `docs/students/student03-voidenko-roman/` |

## Правила роботи

- Основна branch: `main`.
- Direct push у `main` заборонений.
- Усі зміни потрапляють у `main` тільки через Pull Request.
- Кожен Pull Request має отримати review від іншого студента.
- Commit messages потрібно писати у semantic commit форматі.

## Workflow студента

```bash
git clone https://github.com/babenkoandrii1623-beep/4th-year.git
cd 4th-year
git switch -c feature/student01-babenko-andrii
mkdir -p docs/students/student01-babenko-andrii
```

Після створення `README.md` у своїй директорії:

```bash
git add docs/students/student01-babenko-andrii/README.md
git commit -m "feat(student01): add Babenko Andrii readme"
git push -u origin feature/student01-babenko-andrii
```

Після push потрібно створити Pull Request з власної branch у `main`.

## Semantic commits

Приклади:

```text
feat(student01): add Babenko Andrii readme
feat(student02): add Kuznietsov Tymofii readme
feat(student03): add Voidenko Roman readme
docs(repo): describe git workflow
chore(repo): add initial repository structure
```

## Releases

Після завершення практичного завдання можна створити tag:

```bash
git switch main
git pull
git tag -a v0.1.0 -m "Complete practical task 1"
git push origin v0.1.0
```
