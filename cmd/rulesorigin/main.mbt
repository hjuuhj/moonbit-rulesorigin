///|
fn main {
  let result = @cli.run(@env.args())
  if result.stdout != "" {
    println(result.stdout)
  }
  if result.stderr != "" {
    println(result.stderr)
  }
}
