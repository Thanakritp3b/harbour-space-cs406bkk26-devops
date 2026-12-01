# Reflection — introduction-to-builds

## What did I do?

I added Go to my `PATH`, built `main.go` with `go build`, ran `./main`, and used `curl localhost:4444` to get the JSON response. For the stretch tasks, I made an arm64 binary, a stripped binary and a Sinatra version (`app.rb`). The Go binary runs without Go installed but needs a compatible system C library, while the Ruby script needs the Ruby interpreter and Sinatra gems.

## What was most surprising?

My native `main` is dynamically linked, but `main-arm64` is statically linked, even though both come from the same code. Stripping also reduced the size from 9,789,554 to 6,643,975 bytes (about 32%), at the cost of losing debug information.

## What's still unclear?

I couldn't log in to my GitHub account from the jenkins machine, so I needed to create a new SSH key. I don't fully understand how the private and public keys work together to prove who I am, or how to manage keys safely on a temporary lab machine.
