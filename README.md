# Screenforgestudio Tap

## How do I install packages?

`brew install screenforgestudio/tap/<package>`

You can also run `brew tap screenforgestudio/tap` and then install by name.
If a formula and a cask share a name, use `brew install --cask` to select the cask.

Or, in a `brew bundle` `Brewfile`:

```ruby
tap "screenforgestudio/tap"
brew "<formula>"
cask "<cask>"
```

## Documentation

`brew help`, `man brew` or check [Homebrew's documentation](https://docs.brew.sh).
