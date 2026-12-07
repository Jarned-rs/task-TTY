#showing tasks
function Show-Tasks {
    param (
        $tasks
    )
    if ($tasks.count -eq 0) {
        Write-Host "No tasks yet"
        return
    }
    Write-Host "Your tasks: " -ForegroundColor DarkBlue
    foreach ($task in $tasks) {
        if ($task.Done -eq $True) {
            $mark = "x"
        }
        else {
            $mark = " "
        }
        Write-Host "[$($mark)] $($task.Id). $($task.Title)"
    }
}

#add task function
function Add-Task {
    param (
        $tasks,
        $title
    )
    if ($tasks.count -eq 0) {
        $newId = 1
    }
    else {
        $newId = ($tasks | Measure-Object -Property Id -Maximum).Maximum
    }
    $newTask = @([PSCustomObject]@{Id = $newId; Title = $title; Done = "$false"})
    $tasks += $newTask
    return $tasks
}

#main task array for now
$tasks = @(
    Add-Task -tasks $tasks -title "Walk the dog"
)

Show-Tasks -tasks $tasks