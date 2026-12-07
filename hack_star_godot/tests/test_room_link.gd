extends GutTest


func test_a_typed_code_is_upper_case_letters_only() -> void:
	assert_eq(RoomLink.normalize("abcd"), "ABCD")
	assert_eq(RoomLink.normalize("  aB cD  "), "ABCD")
	assert_eq(RoomLink.normalize("a1b-c2d"), "ABCD")
	assert_eq(RoomLink.normalize(""), "")


func test_a_code_is_cut_at_four_letters_and_short_ones_are_not_complete() -> void:
	assert_eq(RoomLink.normalize("abcdefg"), "ABCD")
	assert_eq(RoomLink.normalize("ab"), "AB")
	assert_false(RoomLink.is_complete("AB"))
	assert_false(RoomLink.is_complete(""))
	assert_false(RoomLink.is_complete("ABCDE"))
	assert_false(RoomLink.is_complete("abcd"))
	assert_false(RoomLink.is_complete("AB1D"))
	assert_true(RoomLink.is_complete("ABCD"))
	assert_true(RoomLink.is_complete(RoomLink.normalize("  k m n p ")))


func test_a_scanned_link_gives_its_room_code() -> void:
	assert_eq(RoomLink.normalize("http://192.168.1.5:8180/?room=kmnp"), "KMNP")
	assert_eq(RoomLink.normalize("https://x.test/game/?a=1&room=wxyz&b=2#top"), "WXYZ")
	assert_eq(RoomLink.normalize("https://x.test/?room=wx%79z"), "WXYZ")
	assert_eq(RoomLink.normalize("https://x.test/?room=abcd#room=zzzz"), "ABCD")
	assert_eq(RoomLink.normalize("https://x.test/?hack=OPENSESAME"), "")
	assert_eq(RoomLink.normalize("https://x.test/?room="), "")


func test_a_scanned_plain_code_is_the_code() -> void:
	assert_eq(RoomLink.normalize("qrst"), "QRST")


func test_the_address_gives_a_code_only_with_room() -> void:
	assert_eq(RoomLink.code_from_address("https://x.test:8060/?room=abcd"), "ABCD")
	assert_eq(RoomLink.code_from_address("https://x.test:8060/"), "")
	assert_eq(RoomLink.code_from_address("https://x.test:8060/?hack=opensesame"), "")
	assert_eq(RoomLink.code_from_address("https://x.test:8060/?debug=1"), "")
	assert_eq(RoomLink.code_from_address(""), "")


func test_the_link_round_trips_to_the_code() -> void:
	var address: String = "http://192.168.1.5:8180/"
	var link: String = RoomLink.link(address, "kmnp")
	assert_eq(link, "http://192.168.1.5:8180/?room=KMNP")
	assert_eq(RoomLink.code_from_address(link), "KMNP")
	assert_eq(RoomLink.normalize(link), "KMNP")


func test_the_socket_url_follows_the_servers_address() -> void:
	assert_eq(RoomLink.socket_url("http://x/api"), "ws://x/api/rooms")
	assert_eq(RoomLink.socket_url("https://x/api"), "wss://x/api/rooms")
	assert_eq(RoomLink.socket_url("http://192.168.1.5:8180/api"), "ws://192.168.1.5:8180/api/rooms")
	var url: String = RoomLink.socket_url("https://play.example.org:8443/api/")
	assert_eq(url, "wss://play.example.org:8443/api/rooms")
	assert_eq(RoomLink.socket_url("http://127.0.0.1:8180/api"), "ws://127.0.0.1:8180/api/rooms")


func test_only_the_given_address_is_in_the_link_and_the_socket_url() -> void:
	var host: String = "192.168.1.5:8180"
	var link: String = RoomLink.link("http://%s/" % host, "ABCD")
	var url: String = RoomLink.socket_url("http://%s/api" % host)
	for text: String in [link, url]:
		assert_true(text.contains(host), text)
		var rest: String = text.replace(host, "")
		assert_eq(rest.count("://"), 1, "one address only: %s" % text)
	assert_eq(link.get_slice("://", 1).get_slice("/", 0), host)
	assert_eq(url.get_slice("://", 1).get_slice("/", 0), host)
