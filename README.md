# DSView for Homebrew

A [Homebrew](https://brew.sh) tap for [DSView](https://github.com/mrehkopf/DSView),
the software for DreamSourceLab logic analyzers and oscilloscopes, in the
mrehkopf fork (logic analyzer stacking, search, a control interface and native
Apple Silicon support).

## Install

```sh
brew install mrehkopf/dsview/dsview
```

Homebrew builds DSView on your Mac, which takes a few minutes; Qt, Python and
the other libraries come from Homebrew. As nothing is downloaded as an app,
macOS doesn't ask you to allow DSView on its first start, as it does for the
disk image from DSView's releases.

Building needs Apple's Command Line Tools. If yours are older than Homebrew
wants, `brew install` stops and says how to update them; do that, then run it
again.

The app is installed as `$(brew --prefix)/opt/dsview/DSView.app`. To have it
in Applications, link it there. If the disk image's `DSView.app` is in
Applications, delete it first.

```sh
ln -sfn "$(brew --prefix)/opt/dsview/DSView.app" /Applications/DSView.app
```

The link keeps pointing at the current version after `brew upgrade`, and Finder
and the Dock open it, but Spotlight may not list it. A copy shows up in
Spotlight too, but has to be made again after each upgrade:

```sh
cp -R "$(brew --prefix)/opt/dsview/DSView.app" /Applications/
```

`DSView` and `dsview-ctl` are on your `PATH` as well.

`brew upgrade` updates it. To build the newest commit on DSView's master branch
instead of the version pinned here:

```sh
brew install --HEAD mrehkopf/dsview/dsview
brew upgrade --fetch-HEAD mrehkopf/dsview/dsview   # later, to update
```

DSView needs macOS 15 (Sequoia) or later. CI builds and tests the formula on
Apple Silicon with macOS 15 and GitHub's newest macOS.

## Contributing

Problems with the formula or installing through Homebrew are welcome here, as
issues or pull requests; CI builds and tests every pull request. Problems with
DSView itself go to [mrehkopf/DSView](https://github.com/mrehkopf/DSView/issues).
