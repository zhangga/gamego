extends Control

const PORT := 19473
const MAX_CLIENTS := 4

@onready var address: LineEdit = $Form/Address
@onready var connect_button: Button = $Form/Connect
@onready var status: Label = $Form/Status
@onready var timeout: Timer = $Timeout

var headless_client := false
var awaiting_ack := false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if OS.has_feature("dedicated_server") or args.has("--server"):
		$Form.hide()
		var peer := ENetMultiplayerPeer.new()
		var error := peer.create_server(PORT, MAX_CLIENTS)
		if error != OK:
			push_error("ENET_SETUP_ERROR %s" % error_string(error))
			get_tree().quit(1)
			return
		multiplayer.multiplayer_peer = peer
		print("ROOM_READY udp=", PORT)
		return

	headless_client = DisplayServer.get_name() == "headless"
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_failure)
	multiplayer.server_disconnected.connect(_on_disconnected)
	timeout.timeout.connect(_on_failure)
	connect_button.pressed.connect(_connect_to_room)
	address.text_submitted.connect(func(_text: String): _connect_to_room())
	if OS.get_name() != "Android":
		address.text = "127.0.0.1"
	var auto_connect := headless_client
	for arg in args:
		if arg.begins_with("--host="):
			address.text = arg.trim_prefix("--host=")
			auto_connect = true
	status.text = "Enter the room server's address and connect."
	if auto_connect:
		_connect_to_room()


func _connect_to_room() -> void:
	if awaiting_ack:
		return
	var host := address.text.strip_edges()
	if host.is_empty():
		if headless_client:
			push_error("ROOM_ADDRESS_REQUIRED")
			get_tree().quit(1)
		else:
			status.text = "Enter the computer's LAN IP first."
		return
	address.release_focus()
	var peer := ENetMultiplayerPeer.new()
	awaiting_ack = true
	connect_button.disabled = true
	var error := peer.create_client(host, PORT)
	if error != OK:
		_finish(false, "ENET_SETUP_ERROR %s" % error_string(error))
		return
	multiplayer.multiplayer_peer = peer
	status.text = "Connecting to %s:%d…" % [host, PORT]
	timeout.start()


func _on_connected() -> void:
	hello.rpc_id(1)


func _on_failure() -> void:
	_finish(false, "ROOM_TIMEOUT_OR_CONNECTION_FAILURE")


func _on_disconnected() -> void:
	if awaiting_ack:
		_on_failure()


@rpc("any_peer", "call_remote", "reliable")
func hello() -> void:
	if multiplayer.is_server():
		var sender := multiplayer.get_remote_sender_id()
		print("ROOM_HELLO peer=", sender)
		acknowledged.rpc_id(sender, sender)


@rpc("authority", "call_remote", "reliable")
func acknowledged(peer_id: int) -> void:
	if peer_id == multiplayer.get_unique_id():
		_finish(true, "ROOM_ACK peer=%d" % peer_id)


func _finish(success: bool, message: String) -> void:
	if not awaiting_ack:
		return
	awaiting_ack = false
	timeout.stop()
	status.text = message
	if success:
		print(message)
	else:
		push_error(message)
	if headless_client:
		get_tree().quit(0 if success else 1)
	else:
		# Swap peers after the current network poll finishes.
		_reset_peer.call_deferred()


func _reset_peer() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	connect_button.disabled = false
