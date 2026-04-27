Simple Test LaTeX output:
  $ mkdir latex_out
  $ cv_tools -t latex -o latex_out ../examples
  $ ls latex_out | sort
  education.tex
  experience.tex
  projects.tex

  $ grep "section{.*}{Education}" latex_out/education.tex
  \section{\faGraduationCap}{Education}
  $ grep "label{sec:education}" latex_out/education.tex
  \label{sec:education}
  $ grep "begin{cvtoolsentrylist}" latex_out/education.tex
  \begin{cvtoolsentrylist}

  $ grep "section{.*}{Professional Experience}" latex_out/experience.tex
  \section{\faHashtag}{Professional Experience}
  $ grep "label{sec:experience}" latex_out/experience.tex
  \label{sec:experience}
  $ grep "begin{cvtoolsentrylist}" latex_out/experience.tex
  \begin{cvtoolsentrylist}

  $ grep "section{.*}{Notable Projects}" latex_out/projects.tex
  \section{\faRocket}{Notable Projects}
  $ grep "label{sec:projects}" latex_out/projects.tex
  \label{sec:projects}
  $ grep "begin{cvtoolsentrylist}" latex_out/projects.tex
  \begin{cvtoolsentrylist}

Simple Test Web output:
  $ mkdir web_out
  $ cv_tools -t web -o web_out ../examples
  $ ls web_out | sort
  education.json
  experience.json
  projects.json

  $ grep "\"title\": \"Education\"" web_out/education.json
    "title": "Education",
  $ grep "\"id\": \"education\"" web_out/education.json
    "id": "education",

  $ grep "\"title\": \"Professional Experience\"" web_out/experience.json
    "title": "Professional Experience",
  $ grep "\"id\": \"experience\"" web_out/experience.json
    "id": "experience",

  $ grep "\"title\": \"Notable Projects\"" web_out/projects.json
    "title": "Notable Projects",
  $ grep "\"id\": \"projects\"" web_out/projects.json
    "id": "projects",

  $ grep "<ul" web_out/experience.json
        "description": "<ul class='cv-tools-list'><li>Designed and implemented a <span class='cv-tools-highlight'>distributed ingestion pipeline</span> processing over 1M events per second.</li><li>Led a team of 4 engineers; established code review and on-call practices.</li><li>Reduced infrastructure cost by <span class='cv-tools-highlight'>40%</span> through query optimisation and caching.</li></ul>"
        "description": "<ul class='cv-tools-list'><li>Contributed to the design of a <span class='cv-tools-highlight'>type-safe</span> DSL for describing hardware circuits.</li><li>Wrote <a class='cv-tools-link' href='https://open-source-lab.io/docs'>documentation</a> and tutorials for new contributors.</li></ul>"

Test error handling:
  $ cv_tools -t pdf -o tmp .
  Error parsing command line:
  
    failed to parse -t value "pdf".
    (Failure
     "The output_type you specified is incorrect. Must be 'latex' or 'web' exactly.")
  
  For usage information, run
  
    cv_tools -help
  
  [1]

  $ mkdir bad_input
  $ printf '{"symbol":"x","title":"T","id":"t","items":[{"title":"A","subtitle":"B","location":"C","start_date":"D","end_date":"E","skills":[],"description":"$hunclosed"}]}' > bad_input/bad.json
  $ mkdir bad_out
  $ cv_tools -t latex -o bad_out bad_input 2>&1; echo
  Error processing bad_input/bad.json: Highlight: Ran out of tokens
  




  $ mkdir malformed_input
  $ printf 'not valid json' > malformed_input/bad.json
  $ cv_tools -t latex -o bad_out malformed_input 2>&1
  Error processing malformed_input/bad.json: ("Yojson__Common.Json_error(\"Line 1, bytes 13-14:\\nInvalid token 'not valid json'\")")
  [1]

  $ cv_tools -t latex -o tmp /non/existent/path
  Uncaught exception:
    
    (Failure "input_location must be a directory.")
  
  Raised at Stdlib.failwith in file "stdlib.ml", line 29, characters 17-33
  Called from Command.For_unix.run.(fun) in file "command/src/command.ml", line 3270, characters 8-270
  Called from Base__Exn.handle_uncaught_aux in file "src/exn.ml", line 126, characters 6-10
  [1]

Test idempotence:
  $ mkdir out1 out2
  $ cv_tools -t latex -o out1 ../examples
  $ cv_tools -t latex -o out2 ../examples
  $ diff -r out1 out2
