Util :: {}.{
	read_input! : path => Try(Str, Str) where [path.read_utf8! : path => Try(Str, err), path.display : path -> Str]
	read_input! = |path| {
		path.read_utf8!().map_err(|err| "Could not read ${path.display()}: ${Str.inspect(err)}")
	}
}
