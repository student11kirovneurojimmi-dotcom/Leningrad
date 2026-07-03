extends Node2D
var coins =0 
@onready var label=$Canvarslaer/Label 
func add_coin():
	coins+=1
	label.text="монеты"+str(coins)
