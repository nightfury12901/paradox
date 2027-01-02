extends Region
## The Heart of the Fracture. Four things stand here, and he may use one.

@export var cradle: Interactable
@export var anvil: Interactable
@export var winch: Interactable
@export var other: Talk


func _ready() -> void:
	super()
	cradle.used.connect(func(_by: Player) -> void: Endings.begin(&"loop"))
	anvil.used.connect(func(_by: Player) -> void: Endings.begin(&"sacrifice"))
	winch.used.connect(func(_by: Player) -> void: Endings.begin(&"beginning"))
	other.finished.connect(func() -> void:
		if Endings.whole_truth():
			TimelineManager.set_fact(&"whole_truth")
			Endings.begin(&"paradox"))
	_weigh()


func _on_fact(fact: StringName) -> void:
	super(fact)
	_weigh()


## What he knows changes what the Architect has to say.
func _weigh() -> void:
	if Endings.whole_truth() and not TimelineManager.has_fact(&"whole_truth"):
		TimelineManager.set_fact(&"whole_truth")
