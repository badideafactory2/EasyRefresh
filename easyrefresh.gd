@tool
extends EditorPlugin

var refresh_button : Button

func _enable_plugin() -> void:
	# Add autoloads here.
	pass


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass


func _enter_tree() -> void:
	refresh_button = Button.new()
	refresh_button.text = "Refresh Plugins"
	refresh_button.flat = true
	refresh_button.pressed.connect(_on_button_pressed)
	add_control_to_container(CONTAINER_TOOLBAR, refresh_button)

func _exit_tree() -> void:
	if refresh_button:
		remove_control_from_container(CONTAINER_TOOLBAR, refresh_button)
		refresh_button.queue_free()

func _on_button_pressed():
	disable_other_plugins()
	enable_other_plugins()

func disable_other_plugins():
	var enabled_plugin_paths = ProjectSettings.get_setting("editor_plugins/enabled")
	var refresh_plugin_name = get_script().resource_path.get_base_dir().get_file()
	var interface = get_editor_interface()

	if enabled_plugin_paths:
		for plugin_path in enabled_plugin_paths:
			var plugin_name = plugin_path.get_base_dir().get_file()
			if plugin_name != refresh_plugin_name and EditorInterface.is_plugin_enabled(plugin_name):
				print("disabling plugin: " + plugin_name)
				EditorInterface.set_plugin_enabled(plugin_name, false)
				
func enable_other_plugins():
	var refresh_plugin_name = get_script().resource_path.get_base_dir().get_file()
	var interface = get_editor_interface()
	var dir = DirAccess.open("res://addons/")
	if dir:
		dir.list_dir_begin()
		var folder_name = dir.get_next()
		while folder_name != "":
			if dir.current_is_dir():
				var cfg_path = "res://addons/" + folder_name + "/plugin.cfg"
				if FileAccess.file_exists(cfg_path):
					var plugin_name = cfg_path.get_base_dir().get_file()
					if plugin_name != refresh_plugin_name and not EditorInterface.is_plugin_enabled(plugin_name):
						print("enabling plugin: " + plugin_name)
						EditorInterface.set_plugin_enabled(plugin_name, true)
			folder_name = dir.get_next()