
function Generate-Parentheses {
    Param (
        [int]$Open,
        [int]$Close,
        [int]$N,
        [string]$Current,
        [ref]$Result
    )

    if ($Current.Length -eq (2 * $N)) {
        $Result.Value += $Current
        return
    }

    if ($Open -lt $N) {
        Generate-Parentheses -Open ($Open + 1) -Close $Close -N $N -Current ($Current + "(") -Result $Result
    }

    if ($Close -lt $Open) {
        Generate-Parentheses -Open $Open -Close ($Close + 1) -N $N -Current ($Current + ")") -Result $Result
    }
}

function Generate-ParenthesesHelper {
    Param (
        [Parameter(Mandatory=$true)]
        [int]$N
    )

    $Result = [ref]@()

    Generate-Parentheses -Open 0 -Close 0 -N $N -Result $Result

    $Result.Value
}

Export-ModuleMember -Function Generate-ParenthesesHelper
