$PEERSIM_JARS = ""
$LIB_JARS = (Get-ChildItem -Path "lib" -Recurse -Filter "*.jar" | ForEach-Object { $_.FullName }) -join ";"
function Compile {
    if (-Not (Test-Path -Path "classes")) {
        New-Item -ItemType Directory -Path "classes"
    }

    $javaFiles = (Get-ChildItem -Recurse -Filter "*.java" | ForEach-Object { $_.FullName }) -join " "
    javac -sourcepath src -classpath "$LIB_JARS;$PEERSIM_JARS" -d classes $javaFiles
}

function Run {
    java -cp "$LIB_JARS;$PEERSIM_JARS;classes" peersim.Simulator example/PGC.cfg
}

function Exp {
    param (
        [string]$size
    )
    java -cp "$LIB_JARS;$PEERSIM_JARS;classes" peersim.Simulator "example/test_${size}_nodes_30_exp.cfg"
}

function Chord {
    Compile
    Run
}

function Generate-Charts {
    ruby gen_percentages.rb
    ruby amount.rb
    ruby gen_charts.rb
}

function Generate-Charts-Filtered {
    param (
        [string]$network
    )
    ruby gen_percentages.rb -n$network
    ruby amount.rb -n$network
    ruby gen_charts.rb -n$network
}

function All {
    Chord
    Generate-Charts
}
