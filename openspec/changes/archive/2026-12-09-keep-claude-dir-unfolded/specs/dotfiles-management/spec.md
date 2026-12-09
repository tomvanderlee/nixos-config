## ADDED Requirements

### Requirement: Directories that must not be folded are pre-created before stowing
Before any dotfiles package is symlinked, the system SHALL create each directory that must remain a real directory (initially `~/.claude`) if it does not already exist, so that symlinking links the package's individual files into it instead of replacing the directory with a symlink into the dotfiles checkout. Packages that target other paths SHALL keep the default symlinking behavior.

#### Scenario: Fresh machine without the directory
- **WHEN** activation runs, `~/.claude` does not exist, and the dotfiles repository contains a package with files under `.claude/`
- **THEN** `~/.claude` is a real directory containing symlinks to those individual files, and files later written into `~/.claude` do not appear in the dotfiles checkout

#### Scenario: Directory already exists
- **WHEN** activation runs and `~/.claude` already exists
- **THEN** the directory and its contents are left untouched

#### Scenario: Other packages are linked as before
- **WHEN** activation symlinks a package that does not target a pre-created directory
- **THEN** it is linked with the default behavior, unchanged by this requirement
