%   Copyright (c) 2026 Janith Petangoda
%   Distributed under the MIT License (See LICENSE file at the root)


\usepackage{fancyhdr}

\ProvidesClass{cv}[2024/01/23 CV class]
\NeedsTeXFormat{LaTeX2e}

\ProcessOptions\relax
\LoadClass{article}

%----------------------------------------------------------------------------------------
% Colors %
%----------------------------------------------------------------------------------------
\RequirePackage{xcolor}

\definecolor{white}{RGB}{255,255,255}
\definecolor{pink}{HTML}{F33A6A}

\colorlet{textcolor}{black}
\colorlet{headercolor}{black}
\colorlet{accent}{pink}

%----------------------------------------------------------------------------------------
% Fonts %
%----------------------------------------------------------------------------------------
\RequirePackage[quiet]{fontspec}
\RequirePackage[math-style=TeX]{unicode-math}

\newfontfamily\bodyfont{Alegreya}[]
\newfontfamily\italic{Alegreya-Italic}[]
\newfontfamily\highlightfont{Alegreya-Bold}[]
\newfontfamily\bold{Alegreya-Bold}[]
\newfontfamily\bolditalic{Alegreya-Bold-Italic}[]
\newfontfamily\headingfont{Alegreya-Bold}[]
\defaultfontfeatures{Mapping=tex-text}
\setmainfont[Mapping=tex-text, Color=textcolor]{Alegreya}

%----------------------------------------------------------------------------------------
% Hyperlinks %
%----------------------------------------------------------------------------------------
\RequirePackage{tikz}

\newcommand{\cvtoolsexternallink}{%
	\tikz[x=1.2ex, y=1.2ex, baseline=-0.05ex]{%
		\begin{scope}[x=1ex, y=1ex]
			\clip (-0.1,-0.1)
			--++ (-0, 1.2)
			--++ (0.6, 0)
			--++ (0, -0.6)
			--++ (0.6, 0)
			--++ (0, -1);
			\path[draw,
				line width = 0.5,
				rounded corners=0.5]
			(0,0) rectangle (1,1);
		\end{scope}
		\path[draw, line width = 0.5] (0.5, 0.5)
		-- (1, 1);
		\path[draw, line width = 0.5] (0.6, 1)
		-- (1, 1) -- (1, 0.6);
	}
}

\RequirePackage[hidelinks]{hyperref}
\hypersetup{
	colorlinks=true,
	linkcolor=black,
	filecolor=magenta,
	urlcolor=black,
	pdftitle={CV},
	pdfpagemode=FullScreen,
}

\newcommand{\cvtoolslink}[2]{\href{#1}{#2\,\cvtoolsexternallink}}

%----------------------------------------------------------------------------------------
% Lists %
%----------------------------------------------------------------------------------------
\RequirePackage{enumitem}

\newlist{cvtoolslist}{itemize}{1}
\setlist[cvtoolslist, 1]
{label=\textbullet,
	partopsep=0em,
	topsep=0em,
	leftmargin=1em,
	rightmargin=10pt
}

%----------------------------------------------------------------------------------------
% Highlight %
%----------------------------------------------------------------------------------------
\newcommand{\cvtoolshighlight}[1]{{\bodyfont{#1}}}


%----------------------------------------------------------------------------------------
% Header %
%----------------------------------------------------------------------------------------

\newcommand{\cvtoolsmakefield}[2]{\raisebox{-0.2\height}{\large \color{black}#1}\ #2\hspace{1.5em}}

%----------------------------------------------------------------------------------------
% Structure %
%----------------------------------------------------------------------------------------
\RequirePackage{parskip}
\RequirePackage{titlesec}

\titlespacing{\section}
{0pt}{1em}{2em}

\renewcommand{\section}[2]{
	{
			{
				\vspace{-0.4\parskip}%
					\large\headingfont\color{headercolor}%
					#1 \  #2  \par\vspace{-2.2\parskip} %

					{\textcolor{accent}{\rule{\linewidth}{1pt}}}
				}
			\par\vspace{-2.5\parskip}}
}

%----------------------------------------------------------------------------------------
% Regular entry environment %
%----------------------------------------------------------------------------------------
\RequirePackage{array}
\RequirePackage{longtable}
\RequirePackage{etoolbox}
\setlength{\tabcolsep}{0pt}
\setlength{\LTpost}{0pt}
\newenvironment{cvtoolsentrylist}{%
		\vspace{-1.0\parsep}%
		\begin{longtable}{p{0.85\linewidth}p{0.15\linewidth}}
		}{%
		\end{longtable}%
		\vspace{-1.2\parsep}%
}
\renewcommand{\bfseries}{\headingfont}
\newcommand{\cvtoolsentry}[7]{%
% #1 -> location
% #2 -> start date
% #3 -> end date
% #4 -> title
% #5 -> subtitle
% #6 -> skills
% #7 -> main text
\parbox[t]{0.97\linewidth}{%
\textbf{#4} \\%
\par\vspace{-2.2\parsep}
{\small\emph{#5}} \\%
\ifstrempty{#6}{
}{%
{\par\vspace{-1.7\parsep}{\bolditalic{Skills}}: {\italic{#6}}}\\
}%
\par\vspace{-2.0\parsep}{#7}\par\vspace{1.5\parsep}%
} &\ifstrempty{#3}{%
	{\normalsize\raggedleft {#2} \\ \hfill #1}
}{%
	{\small\raggedleft {#2 -- #3} \\ \hfill #1}
}\\}

%----------------------------------------------------------------------------------------
% flatitems environment %
%----------------------------------------------------------------------------------------
\newenvironment{cvtoolsflatitems}{
	\vspace{-0.7\parsep}
}{\par\vspace{-1.7\parsep}}
\newcommand{\cvtoolsflatitem}[2]{
	% #1 -> title
	% #2 -> contents
	\textbf{#1:} \emph{#2}\\
}

%----------------------------------------------------------------------------------------
% multicolumnlist environment %
%----------------------------------------------------------------------------------------
\RequirePackage{multicol}

\newlist{cvtoolsmulticolumnlistdef}{itemize}{1}
\setlist[cvtoolsmulticolumnlistdef, 1]
{label={},
	partopsep=0em,
	topsep=0em,
	leftmargin=0em,
	rightmargin=10pt
}

\newenvironment{cvtoolsmulticolumnlist}[1]{
	\vspace{-1.5\parsep}
	\begin{multicols}{#1}
		\begin{cvtoolsmulticolumnlistdef}
			}{\end{cvtoolsmulticolumnlistdef}\end{multicols}\par\vspace{-1.5\parsep}}

\newcommand{\cvtoolsmulticolumnitem}[2]{
	% #1 -> title
	% #2 -> contents
	\item{\parbox[t]{0.5\textwidth}{\bold{#1}\bodyfont\\\raggedright\emph{#2}}}
}


%----------------------------------------------------------------------------------------
% Other tweaks %
%----------------------------------------------------------------------------------------

\RequirePackage[left=1.44cm,top=-0.5cm,right=1.44cm,bottom=2.7cm,nohead,nofoot]{geometry}
