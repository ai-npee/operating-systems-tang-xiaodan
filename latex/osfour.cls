\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{osfour}[2026/12/19 Computer Operating Systems, fourth edition]
\LoadClass[10pt,openany,twoside]{book}
\RequirePackage{geometry,fancyhdr,xcolor,booksemantic,fancyvrb}
\geometry{paperwidth=485.57bp,paperheight=713.97bp,inner=45bp,outer=25bp,top=73bp,bottom=40bp,headheight=16bp,headsep=5bp,footskip=19bp}
\definecolor{osred}{HTML}{A53136}
\makeatletter
\renewcommand\normalsize{\@setfontsize\normalsize{10.35bp}{15.35bp}\abovedisplayskip=5pt\belowdisplayskip=5pt}
\normalsize
\setlength\parindent{2em}
\setlength\parskip{0pt}
\setlength\emergencystretch{1.75em}
\renewcommand\thefigure{\thechapter-\arabic{figure}}
\renewcommand\thetable{\thechapter-\arabic{table}}
\renewcommand\chaptermark[1]{\markboth{第\oschinese{\value{chapter}}章\quad#1}{}}
\newcommand\oschinese[1]{\ifcase#1 零\or 一\or 二\or 三\or 四\or 五\or 六\or 七\or 八\or 九\or 十\or 十一\or 十二\fi}
\newcommand\osleaf{\ensuremath{\diamond}\,\thepage\,\ensuremath{\diamond}}
\fancypagestyle{plain}{\fancyhf{}\fancyhead[LE]{\small 计算机操作系统}\fancyhead[RO]{\small\leftmark}\fancyfoot[LE,RO]{\osleaf}\renewcommand\headrulewidth{.6pt}}
\pagestyle{plain}
\renewcommand\@makechapterhead[1]{\vspace*{43bp}{\centering\sffamily\bfseries\fontsize{22bp}{29bp}\selectfont 第\oschinese{\value{chapter}}章\quad#1\par}\vskip22bp}
\renewcommand\@makeschapterhead[1]{\vspace*{43bp}{\centering\sffamily\bfseries\fontsize{20bp}{27bp}\selectfont #1\par}\vskip21bp}
\renewcommand\section{\@startsection{section}{1}{\z@}{9bp}{6bp}{\centering\large\sffamily\bfseries}}
\renewcommand\subsection{\@startsection{subsection}{2}{\z@}{6bp}{2bp}{\sffamily\bfseries}}
\renewcommand\@makecaption[2]{\vskip .3em{\centering\small #1\quad#2\par}}
\hypersetup{pdftitle={计算机操作系统（第四版）},pdfauthor={汤小丹；梁红兵；哲凤屏；汤子瀛},bookmarksnumbered}
\newcommand\bookbookmarkmodule[2]{\clearpage\thispagestyle{empty}\pdfbookmark[0]{#1}{osmodule#2}}
\newcommand\bookmaketoc{\tableofcontents}
\newcommand\bookpaged[1]{\clearpage}
\newcommand\bookchapter[2]{\chapter{#1}\label{#2}}
\newcommand\booksection[2]{\section{#1}\label{#2}}
\newcommand\booksubsection[2]{\subsection{#1}\label{#2}}
\setmonofont{Noto Sans Mono CJK SC}
\DefineVerbatimEnvironment{bookcode}{Verbatim}{fontsize=\small,xleftmargin=3em,baselinestretch=1.15}
\newenvironment{programstatements}{\par\smallskip\noindent\hspace{3em}\begin{tabular}{@{}l@{}}}{\end{tabular}\par\smallskip}
\newenvironment{bookbody}{\par\ignorespaces}{\par}
\newenvironment{bookcontinuation}{\par\noindent\ignorespaces}{\par}
\newenvironment{bookintro}{\par\smallskip\noindent\rule{.40\linewidth}{.35pt}\par\smallskip}{\par\smallskip\hfill\rule{.40\linewidth}{.35pt}\par\medskip}
\newenvironment{ositem}[1]{\par\noindent\hspace{2em}\sffamily\bfseries #1\par\normalfont\ignorespaces}{\par}
\renewenvironment{sourcefigure}{\par\smallskip\noindent\begin{minipage}{\linewidth}\centering\def\@captype{figure}}{\end{minipage}\par\smallskip}
\newcommand\osfigref[1]{\hyperref[#1]{图\,\ref*{#1}}}
\newcommand\osfrontheading[1]{\vspace*{22bp}{\centering\rule[.45ex]{40bp}{.35pt}\quad\sffamily\bfseries\large #1\quad\rule[.45ex]{40bp}{.35pt}\par}\vskip18bp}
\newcommand\oslocalart[1]{\includegraphics[width=#1]{figures/cover-art.jpg}}
\newcounter{ositemnum}
\newcommand\osresetitems{\setcounter{ositemnum}{0}}
\newenvironment{osnumbereditem}[1]{\refstepcounter{ositemnum}\begin{ositem}{\arabic{ositemnum}.\enspace#1}}{\end{ositem}}
\newcommand\osendperiod{\hspace{.18em}}
\newcommand\osfixedtocrow[3]{\par\noindent\ifcsname r@#3\endcsname\hyperref[#3]{#1\dotfill#2}\else#1\dotfill#2\fi\par}
\newenvironment{osexercises}{\begin{sourcelist}[\arabic*.]}{\end{sourcelist}}
\newcounter{ostocchapter}
\newcounter{ostocsection}
\newcommand\ostocchapter[3]{\stepcounter{ostocchapter}\setcounter{ostocsection}{0}\vspace{13bp}\osfixedtocrow{\textbf{第\oschinese{\value{ostocchapter}}章\quad#1}}{#2}{#3}}
\newcommand\ostocsection[3]{\stepcounter{ostocsection}\osfixedtocrow{\hspace{1em}\arabic{ostocchapter}.\arabic{ostocsection}\quad#1}{#2}{#3}}
\newcommand\ostocex[2]{\osfixedtocrow{\hspace{1em}习题}{#1}{#2}}
\newcommand\ostocleaf[1]{\vfill\noindent\ifodd#1\hfill\fi\textbullet\,#1\,\textbullet\par\clearpage\thispagestyle{empty}}
\ExplSyntaxOn
\cs_new:Npn \osthree:n #1 {\int_compare:nNnT{#1}<{100}{0}\int_compare:nNnT{#1}<{10}{0}\int_eval:n{#1}}
\NewDocumentCommand\bookinput{mm}{
 \int_compare:nNnTF{#1}<{1}{\ClassError{osfour}{Page range below one}{Use positive printed page numbers}}
  {\int_compare:nNnTF{#2}<{#1}{\ClassError{osfour}{Reversed page range}{Use ascending page numbers}}
   {\int_step_inline:nnn{#1}{#2}{
      \tl_set:Nx\l_tmpa_tl{pages/pages-\osthree:n{##1}.tex}
      \exp_args:NV\file_if_exist:nTF\l_tmpa_tl
       {\exp_args:NV\file_input:n\l_tmpa_tl}
       {\ClassError{osfour}{Missing~source~page~\l_tmpa_tl}{Check~the~printed~page~number}}}}}}
\ExplSyntaxOff
\makeatother
\endinput
