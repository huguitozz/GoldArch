# ~/.bashrc de Gold Arch
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias grep='grep --color=auto'

# Prompt dorado
PS1='\[\e[38;2;212;175;55m\]\u@\h\[\e[0m\] \[\e[38;2;245;215;122m\]\w\[\e[0m\] \$ '

# Saludo con fastfetch (una vez por terminal, solo si está instalado)
command -v fastfetch >/dev/null && fastfetch
