///|
fn main {
  let args = @env.args()
  let user_args = if args.length() > 0 { args[1:].to_owned() } else { [] }
  let result = @cli.run(user_args)
  if result.stdout != "" {
    println(result.stdout)
  }
  if result.stderr != "" {
    println(result.stderr)
  }
}
