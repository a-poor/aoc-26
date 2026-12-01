app [main!] {
	cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	roc: "0.1.0",
}

import cli.Path
import cli.Stdout
import cli.Stderr
import Util

solve : Str -> U64
solve = |text| text.to_utf8().count_if(|byte| byte == '#')

expect solve("#.#\n##\n") == 4

main! = |args| {
	match args.get(0) {
		Err(_) => {
			_ = Stderr.line!("Pass an input file path.")
			Err(Exit(1))
		}
		Ok(arg) => {
			path = Path.from_os_str(arg)
			match Util.read_input!(path) {
				Ok(text) => Stdout.line!(solve(text).to_str())
				Err(err) => {
					_ = Stderr.line!(err)
					Err(Exit(1))
				}
			}
		}
	}
}
