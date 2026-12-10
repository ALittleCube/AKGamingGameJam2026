extends Control

@onready var main_menu: Control = $MainMenu
@onready var credits_overlay: Control = $CreditsOverlay

@onready var start_button: Button = $MainMenu/Menu/StartButton
@onready var credits_button: Button = $MainMenu/Menu/CreditsButton
@onready var exit_button: Button = $MainMenu/Menu/ExitButton
@onready var back_button: Button = $CreditsOverlay/CenterContainer/CreditsBox/CreditsContent/BackButton


func _ready() -> void:
	# Button-Signale verbinden
	start_button.pressed.connect(_on_start_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	back_button.pressed.connect(_on_back_pressed)

	# Anfangszustand
	main_menu.visible = true
	credits_overlay.visible = false


# ==========================================
# START GAME
# ==========================================

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Main.tscn")


# ==========================================
# CREDITS
# ==========================================

func _on_credits_pressed() -> void:
	main_menu.visible = false
	credits_overlay.visible = true


func _on_back_pressed() -> void:
	show_main_menu()


func show_main_menu() -> void:
	credits_overlay.visible = false
	main_menu.visible = true


# ==========================================
# EXIT
# ==========================================

func _on_exit_pressed() -> void:
	get_tree().quit()


# ==========================================
# ESC-TASTE
# ==========================================

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and credits_overlay.visible:
		show_main_menu()
		get_viewport().set_input_as_handled()
