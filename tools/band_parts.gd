# What the bagpipes, the lute and the harpsichord have to play (band_music.gd's RECORDED), written out for
# tools/band_stems.py, which performs it from real recordings. Its header says how the two are run.
#   godot --headless --path . -s res://tools/band_parts.gd -- C:/some/folder      (writes band_parts.json there)
extends SceneTree

const BandMusic = preload("res://scripts/band_music.gd")


func _init() -> void:
	var songs := []
	for s in BandMusic.SONGS.size():
		var song: Dictionary = BandMusic.SONGS[s]
		var parts := {}
		var marks := {}
		for inst: String in BandMusic.RECORDED:
			parts[inst] = BandMusic.events(s, inst)
			marks[inst] = mark(inst, s)
		songs.append({"id": song["id"], "bpm": song["bpm"], "beats": song["beats"], "chords": chords(s), "home": home(s), "parts": parts, "marks": marks})
	var path: String = OS.get_cmdline_user_args()[0].path_join("band_parts.json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(songs))
	f.close()
	print("written: ", path)
	quit()


# Every bar's chord (or its halves'): [[start s, [pitch classes]], ...]
static func chords(s: int) -> Array:
	var song: Dictionary = BandMusic.SONGS[s]
	var bar := 60.0 / float(song["bpm"]) * int(song["beats"])
	var written: Array = song["chords"]
	var out := []
	for b in int(song["bars"]):
		var names := (written[b % written.size()] as String).split("/")
		for j in names.size():
			var ch := BandMusic._chord(names[j])
			out.append([(b + float(j) / names.size()) * bar, (ch[1] as Array).map(func(iv): return (int(ch[0]) + int(iv)) % 12)])
	return out


# The pitch class the pipes' drones hold.
static func home(s: int) -> int:
	return BandMusic.NOTE[BandMusic.SONGS[s]["parts"]["bagpipes"]["home"]]


# A fingerprint of everything a performance is made from. band_stems.py notes it beside the stem it makes
# (tests/band_stems.json) and test_band.gd compares: a part edited without being performed again is caught.
static func mark(inst: String, s: int) -> String:
	var song: Dictionary = BandMusic.SONGS[s]
	var lines := PackedStringArray(["%s %s bpm %.3f beats %d home %d" % [song["id"], inst, song["bpm"], song["beats"], home(s) if inst == "bagpipes" else 0]])
	for c: Array in chords(s):
		lines.append("%.4f %s" % c)
	for e: Array in BandMusic.events(s, inst):
		lines.append("%.4f %.4f %s %.2f" % e)
	return "\n".join(lines).sha256_text().left(16)
