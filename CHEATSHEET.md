# NEOVIM CHEAT SHEET            (q = close · <leader> = Space · full list: <leader>? · details: README.md)

## FIND THINGS FAST
 Space Space   open buffers          Space ff   find file            Space fF   find file (incl. hidden)
 Space fg      live grep             Space fG   grep, skip build dirs   Space fw  word under cursor
 Space fs      (visual) grep selection   Space ft  TODO/FIXME list    Space fr / fR  recent files (all / project)
 Space fm      git-modified files    Space f/   lines in this file   Space fl   resume last search
 Space fd      diagnostics           Space fh   help tags            Space fk / ?  search all keybindings
 -             file explorer         Space -    explorer at this file       Space j   jump to any visible text

## TABS (every open file is a numbered tab)
 Alt+1 … Alt+9, Alt+0 (=10th)   go to tab        Alt+h / Alt+l   previous / next tab
 Alt+q  close tab (window stays)   Space bp pin   Space bP pick by letter   Space bo close others
 Space b< / b>  move tab left/right      Space bb  last tab      Space bn  new empty buffer

## WINDOWS (splits)
 Alt+w  or  Space ww   LETTER APPEARS ON EVERY WINDOW -> press it -> you are there (any window, 1 step)
 Ctrl+h/j/k/l          move to neighbour        Space wx  swap buffers with a picked window
 Space wv / ws         split vertical / horizontal      Space wc close   Space wo only this one
 Space wm  maximize/restore    Space w=  equalize    Space wH/J/K/L  move window to edge
 Ctrl+arrows           resize                   Space j   jump cursor to any text in any window

## CODE (LSP)
 gd definition   gD declaration   gy type   grr references   gri implementations   K hover docs
 Space la  code action     Space ln  rename     Space cf  format (visual = selection)
 Space ls  symbols in file Space lS  symbols in project   Space lr/ld/li/lt  pickers
 Space lh  hover    Ctrl+k (insert)  argument hints       Space lI  LSP status   Space lR  restart LSP
 ]d [d any diagnostic  ]e [e errors  ]w [w warnings   Space le  line diagnostic   Space qd  all -> quickfix
 [x   jump to start of current function (sticky header)   gS  split/join arguments
 Completion: Ctrl+Space open · Enter accept · Ctrl+n/p select · Tab/S-Tab snippet jump · Ctrl+e close

## RUN / TERMINAL
 Space cr  compile & run file    Space cm  make    Space cc  repeat last run
 Alt+t  or  Space tt   show/hide terminal         Alt+\  or  Space tf   floating terminal
 Space th below · tv right · td in file folder · tp pick existing · tx close (asks if busy)
 In terminal: Esc Esc or Ctrl+\ Ctrl+\  = normal mode · Alt+h/j/k/l  = other window · Alt+w pick window · Alt+1..0 tabs

## GIT
 Space gg  status (fugitive)   Space gG  lazygit   Space gd  diff    Space gf  blame file   Space gB  blame line
 Space gp  preview hunks       Space gs  stage hunk   Space gr  reset hunk   Space gq  hunks -> quickfix
 Space gh  pick hunks   gc  commits   gC  commits of file   gb  branches    Space gl log   gP push   gu pull
 [h ]h  next/prev hunk          ghgh / gHgH  stage / reset hunk (built in)

## QUICKFIX / FOLDS / SESSIONS
 Space qo open  qc close  qt toggle  qx clear  ql location list  qr (or dd) remove item   [q ]q next/prev
 Space zo open all folds   zc close all   za toggle   zf focus current fold     (also zR zM za zc zo)
 Space Ss save session   SL load this project's   Sl pick   Sd delete

## EDIT HELPERS
 Ctrl+s save · Space W save · Space Q quit all · Alt+j/k move line · J/K (visual) move block
 Space s  replace word in file    Space d  delete w/o yanking     p (visual)  paste w/o losing clipboard
 Space ei reindent file   e= reindent paragraph   ew trim spaces   ef copy filename   ey/eY copy path   ea copy file
 sa / sd / sr  surround add/delete/replace  (saiw"  sd"  sr"')      gcc  comment line   gc{motion}  comment
 af/if call   aa/ia argument   ab/ib bracket   aq/iq quote   aB whole buffer   ai/ii indent block

## TOGGLES · PLUGINS · MISC
 Space uf format-on-save   uw wrap   un relative numbers   us spell   ud diagnostics   uh inlay hints   uu undo tree
 Space pl plugins (Lazy)   pu update   ps sync   pc clean   pm Mason   pi install all language tools   pe edit config
 Space H / F1  this sheet   Space re  restart Neovim   :checkhealth   :Lazy   :Mason

## VIM BASICS YOU MAY FORGET
 Move: w b e (words) · 0 ^ $ (line) · gg G (file) · { } (paragraph) · % (matching bracket) · 5j · Ctrl+d/u (half page)
 Edit: i a o O (insert) · x · dd yy p · ciw (change word) · ci" ci( (change inside) · . (repeat) · u Ctrl+r (undo/redo)
 Select: v V Ctrl+v · * # (search word) · / ? n N · :%s/old/new/g · :g/pat/d · qa…q @a (record/play macro)
 Files: :w :q :wq :q! · :e file · :bd · gf (open file under cursor) · Ctrl+o / Ctrl+i (jump back/forward)
