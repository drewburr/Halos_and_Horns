# Known see-through spots left ON PURPOSE (tests/test_faces.gd reads this): each is
# [kind, what, where (building space), within m, why it is left]. They print as "known" and don't fail the test;
# anything NOT on this list fails it. When you fix one, take its line out (run test_faces with --all: a line that
# matches nothing is reported). Never add a line to silence a new finding without looking at it: render it first
# (tests/test_faces.gd's header says how) and write down why it stays.
# Rebuilt Dec 9 after the second sweep: every other spot on every walk-in building was fixed.
extends RefCounted

const LIST := [
	# The caged skeleton's jaw (den_skull.gd variant 1): a 3 cm strip wound against its neighbours, only from the
	# cage's side at arm's length; the loft and quad winding fixes didn't reach it.
	["den", "flipped", Vector3(-0.08, 2.79, 0.56), 0.06, "den_skull.gd: 3 cm strip of the caged skeleton's jaw wound the wrong way, cause not found"],
	# Dec 20, the 36 Heavenly / Hellish buildings: these five are the test's own 20 cm air grid leaking a camera INTO a
	# sealed space (a grid cell straddling a wall counts as open air). Each was rendered from the camera the test used
	# (--shots): the camera sits inside the wall, dormer or nave, so it sees the backs of that room's own faces. From
	# outside, every one of them is closed and looks right. No game camera can stand there.
	["holy_home_b", "hole", Vector3(-0.25, 6.01, 1.45), 0.1, "test camera inside the sealed dormer (20 cm grid leak), sees the back of its own glass and plaster"],
	["hell_home_b", "hole", Vector3(0.02, 2.26, -0.22), 0.1, "test camera 10 cm inside the side wall (20 cm grid leak); closed from outside"],
	["hell_church", "hole", Vector3(2.49, 1.42, 0.42), 0.1, "test camera inside the sealed nave behind the smashed stained glass (20 cm grid leak)"],
	["hell_church", "hole", Vector3(-2.79, 0.94, 1.40), 0.1, "test camera inside the sealed nave behind the smashed stained glass (20 cm grid leak)"],
	["hell_church", "hole", Vector3(2.81, 0.94, -0.57), 0.1, "test camera inside the sealed nave behind the smashed stained glass (20 cm grid leak)"],
]
