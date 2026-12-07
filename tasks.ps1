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
    $newTask = @([PSCustomObject]@{Id = $newId; Title = $title; Done = "$false" })
    $tasks += $newTask
    return $tasks
}

#main task array for now
$tasks = @()
$running = $true

while ($running -eq $true) {
    Write-Host "Welcome to task-TTY!"
    Write-Host "0. Quit"
    Write-Host "1. Show Tasks"
    Write-Host "2. Add a task"
    $choice = Read-Host "Enter a number to start"
    switch ($choice) {
        "0" {
            $running = $false
            if ($running -eq $false) {
                break
            }
        }
        "1" {
            Show-Tasks -tasks $tasks
        }
        "2" {
            $title = Read-Host "Enter a title for your new task: "
            $tasks = @(Add-Task -tasks $tasks -title $title)
            Write-Host "Added" -ForegroundColor Green
        }

    }
}