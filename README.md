# LaunchCore-Command-Employee

`lcl_employee` is a Ruby library for employee-facing commands in the
LaunchCore spoke ecosystem.

## Structure

- `lib/lcl_employee.rb` — entry point; sets up autoloads and memoized DB access
- `lib/lcl_employee/profile.rb` — employee profile commands
- `lib/lcl_employee/onboarding.rb` — onboarding commands
- `lib/lcl_employee/integration.rb` — inter-spoke calls to `lcl-payroll` and `lcl-timeclock`
- `lib/lcl_employee/db.rb` — SQLite connection setup

## Usage

```ruby
require 'lcl_employee'

LclEmployee.db  # lazily connects via LclEmployee::DB
```

Integration commands expect a spoke object that responds to
`authenticate!`, `claims`, and `options[:auth_token]`.
