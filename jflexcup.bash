#!/bin/bash
set -euo pipefail
java -jar java-cup-11b.jar BashParser.cup
jflex BashLexer.flex
javac -cp .:./java-cup-11b.jar *.java
java -cp .:java-cup-11b-runtime.jar BashMain "bash-tests.txt"
