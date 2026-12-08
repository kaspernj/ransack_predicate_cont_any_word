# RansackPredicateContAnyWord

This gem adds the "cont_any_word" predicate to Ransack for filtering more natural and human.

## Usage

The predicate matches words case-insensitively. When attributes are combined
with OR, the words can match across columns, including columns on associations.

```ruby
User.ransack(email_cont_any_word: "@example.com test").result
```

It is also possible to search for whole sentences
```ruby
User.ransack(encrypted_password_cont_any_word: '"yeah this is my password" password some').result
```

For OR-combined attributes, each word may match in different columns:
```ruby
User.ransack(email_or_encrypted_password_cont_any_word: "@example.com encrypted_password").result
```

## Installation
Add this line to your application's Gemfile:

```ruby
gem 'ransack_predicate_cont_any_word'
```

And then execute:
```bash
$ bundle
```

Or install it yourself as:
```bash
$ gem install ransack_predicate_cont_any_word
```

## Contributing
Contribution directions go here.

## License
The gem is available as open source under the terms of the [MIT License](http://opensource.org/licenses/MIT).
