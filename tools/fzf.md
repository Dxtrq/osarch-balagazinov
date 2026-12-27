# fzf -- pick one line out of any list

**Presented:** 3 November 2026, Balagazinov / Baimagambet  
**Slides:** [fzf-slides.pptx](fzf-slides.pptx)

## The problem

You ran a long `robocopy` command last week and need it again. `Ctrl+R` in bash
finds it only if you remember an exact piece of it, and it shows one match at a
time. Files are the same story: run `find`, read forty lines, copy a path with
the mouse, paste it after `vim`.

## What we showed

fzf reads a list, lets you narrow it by typing, and prints the line you pick.
We used that to build a small file explorer in the terminal.

**1. Command history.** After this line in `~/.bashrc`, `Ctrl+R` opens the whole
history as a list you can filter:

```
eval "$(fzf --bash)"
```

Typing `rbmir` is enough to get back
`robocopy C:\dojo C:\dojo-copy /MIR /XF *.txt`.

**2. Find a file, preview it, open it.**

```
find . -type f | fzf --preview 'cat {}' --bind 'enter:become(vim {})'
```

`{}` is the highlighted line. In this repository (about 250 files) typing
`l7read` leaves three files, one of them `labs/lab07-cli-dojo/README.md`.
Enter opens the chosen one in vim.

**3. Find a folder and go there.**

```
fcd() {
  local dir
  dir=$(find . -type d | fzf --preview 'ls -la {}') && cd "$dir"
}
```

This has to be a shell function. A script runs in a child process, and a child
process cannot change the folder of the shell that started it.

**4. Both in one window.** `Ctrl+D` switches to folders, `Ctrl+F` back to files:

```
F='find . -type f'; D='find . -type d'
$F | fzf --prompt 'file> ' \
  --preview '[ -d {} ] && ls -la {} || cat {}' \
  --bind "ctrl-d:change-prompt(dir> )+reload($D)" \
  --bind "ctrl-f:change-prompt(file> )+reload($F)"
```

The slides use `fd` and `bat` instead of `find` and `cat`. They are faster and
add colour, but they are separate installs. The commands above need only fzf.

## When to reach for it

When you have a list, need one line from it, and remember only bits of that
line: an old command, a file deep in a tree, a process, a git branch.

How it differs from what is already there:

- `Ctrl+R` in bash needs an exact piece of the command and shows one match at a
  time. fzf shows all matches at once and lets you skip letters.
- `grep` filters once and prints. To change the pattern you run it again, and you
  still copy the result by hand. fzf filters as you type and passes your choice
  to the next command.
- `Tab` completes a name only from its beginning, one folder at a time.

When not to use it:

- In a script that runs on its own. fzf waits for a person; use `grep` or `find`.
- To search *inside* files. By default it matches the file names; use `grep -rn`.
- When you already know the exact path. Typing it is quicker.

One limit to know: letters can be skipped, but their order matters. `robocpoy`
does not find `robocopy`.

## Installing

- Linux: `sudo apt install fzf`
- Windows: `winget install junegunn.fzf`

`eval "$(fzf --bash)"` needs fzf 0.48 or newer; check with `fzf --version`.
In PowerShell the pipe works straight away
(`Get-ChildItem -Recurse -File -Name | fzf`), but fzf has no `Ctrl+R` setup of
its own for PowerShell. The separate PSFzf module adds it.
