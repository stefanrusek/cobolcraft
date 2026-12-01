---
spile: ticket
id: CC-0093
type: feature
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-30
relations:
  depends_on: []
  relates_to: [CC-0092]
  supersedes: []
implementation:
  branch: 011-build-speed
  pr: https://github.com/stefanrusek/cobolcraft/pull/13
---

# CC-0093: Optional ccache for the C compile, shared across worktrees

## Summary
When ccache is available (on PATH, or forced with CC_CCACHE=1) every C compile of the build goes through it: the C that
cobc generates from each COBOL source and the shim's C. The generated C is made identical from run to run and from
worktree to worktree, so a compile that another build or another worktree already did is a cache hit. Without ccache
the build is unchanged.

## User Stories

### As a Contributor, I want an unchanged source compiled once across my worktrees
- Given ccache on PATH and CC_CCACHE unset, When a package is built, Then cobc compiles its generated C through ccache.
- Given CC_CCACHE=0, When a package is built, Then no compile goes through ccache.
- Given a second worktree with the same sources, When it builds them, Then the compiles are cache hits.

## Functional Requirements
- FR-001: CC_CCACHE (auto by default, 1 or 0; environment or build/local.mk) selects ccache.
- FR-002: Under ccache a COBOL source is translated to a C file of a fixed name under build/<pkg>/c/ and compiled from
  it; SOURCE_DATE_EPOCH fixes the date and time cobc writes; CCACHE_BASEDIR is the repository.

## Notes
> [!NOTE]
> ccache was not installed on the reference Mac when this was written (`brew install ccache` is the operator's call),
> so cache hits, coverage builds through the cache and hits across worktree paths are verified only once it is.
