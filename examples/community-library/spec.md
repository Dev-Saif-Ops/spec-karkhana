# Community Library

A small neighbourhood library lends books to members, tracks who has what, and reminds people when books are due. This is a fictional example spec for trying Karkhana end to end. All names and numbers below are made up.

## Technology Stack

Stack A (local only), as in Karkhana's `templates/spec.md`. Not needed: video, PDF.

## Working Methodology

The full text of `house-rules.md`, unchanged (added by `/karkhana:spec`).

## User Roles

### Librarian
- `/librarian/login` - Ability to log in with email and password.
- `/librarian/dashboard` - Counts of books, members, active loans and overdue loans, with a branch filter [all branches by default].
- `/librarian/branches/manage` - Ability to create, inline edit, delete with confirmation, search and export branches to Excel [delete refused while a branch has books].
- `/librarian/books/create` - Ability to add books in bulk via Excel [check books.xlsx below; the whole file fails if any ISBN repeats or a branch name is unknown].
- `/librarian/books/manage` - Ability to view, inline edit, delete with confirmation, search/filter and export books to Excel [delete refused while a book is on loan].
- `/librarian/volunteers/manage` - Ability to create, inline edit, deactivate, search and export volunteer accounts [new accounts get a one-time password reset link, never an exported password].
- `/librarian/members` - Ability to view, search and export members, and deactivate a member [refused while they hold a book].
- `/librarian/loans` - Ability to view all loans with status filter (active, returned, overdue) and export to Excel.

### Volunteer
- `/volunteer/login` - Ability to log in with email and password.
- `/volunteer/checkout` - Ability to lend a book to a member by scanning or typing the ISBN and the member card number [refused if the book is already on loan or the member already holds 3 books].
- `/volunteer/return` - Ability to return a book by ISBN [marks the loan returned with today's date; a late return shows how many days late].
- `/volunteer/loans` - Ability to view active and overdue loans for their own branch, with search.

### Member
- `/member/signup` - Ability to sign up with full name, email [unique], card number [unique, from the library card], home branch and password.
- `/member/login` - Ability to log in with email and password.
- `/member/catalogue` - Ability to search books across all branches and see if each copy is available.
- `/member/loans` - Ability to see their current loans with due dates and their past loans.
- `/member/photo` - Ability to upload a profile photo [optional].

## Sample Data

### branches
| Branch Name |
|---|
| Riverside |
| Hilltop |

### books
| ISBN | Title | Author | Branch Name |
|---|---|---|---|
| 9780000000011 | The Quiet Garden | A. Example | Riverside |
| 9780000000028 | Numbers for Everyone | B. Sample | Hilltop |

### librarians
| Full Name | Email | Password |
|---|---|---|
| Demo Librarian | librarian@example.test | demo-only-change-me |

### volunteers
| Full Name | Email | Branch Name |
|---|---|---|
| Demo Volunteer | volunteer@example.test | Riverside |

## Storage Buckets

### member-photos
- access control: private
- allowed mime types: image/jpeg, image/png
- max file size: 5mb

## Additional Notes

- How long is a loan? -> 14 days from checkout.
- How many books can a member hold? -> 3 at a time.
- Are there fines? -> No. Overdue loans are only highlighted.
- Can a book move between branches? -> Yes, a librarian edits its branch; refused while on loan.
- Password export or reset link? -> Reset link only. Passwords are stored as Bcrypt hashes and are never shown.
- How are photos uploaded? -> Directly from the browser to the bucket with a presigned upload URL.
- What happens to a deactivated member's history? -> Kept for reports; they can no longer log in.
