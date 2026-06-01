extends RefCounted

const INTENT_NONE := "none"
const INTENT_RESET := "reset"
const INTENT_NEXT_MISSION := "next_mission"
const INTENT_OPEN_CAMP := "open_camp"
const INTENT_CONFIRM := "confirm"
const INTENT_CANCEL := "cancel"
const INTENT_STABILIZE := "stabilize"
const INTENT_TOGGLE_TILEMAP_PREVIEW := "toggle_tilemap_preview"
const INTENT_CLOSE := "close"
const INTENT_SAVE := "save"
const INTENT_LOAD := "load"
const INTENT_TOGGLE_DEPLOYMENT := "toggle_deployment"

func battle_key_intent(keycode: Key) -> String:
	match keycode:
		KEY_R:
			return INTENT_RESET
		KEY_N:
			return INTENT_NEXT_MISSION
		KEY_C:
			return INTENT_OPEN_CAMP
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			return INTENT_CONFIRM
		KEY_Q, KEY_ESCAPE:
			return INTENT_CANCEL
		KEY_E:
			return INTENT_STABILIZE
		KEY_T:
			return INTENT_TOGGLE_TILEMAP_PREVIEW
	return INTENT_NONE

func movement_delta(keycode: Key) -> Vector2i:
	match keycode:
		KEY_UP, KEY_W:
			return Vector2i(0, -1)
		KEY_DOWN, KEY_S:
			return Vector2i(0, 1)
		KEY_LEFT, KEY_A:
			return Vector2i(-1, 0)
		KEY_RIGHT, KEY_D:
			return Vector2i(1, 0)
	return Vector2i.ZERO

func camp_key_intent(keycode: Key) -> String:
	match keycode:
		KEY_C, KEY_ESCAPE, KEY_Q:
			return INTENT_CLOSE
		KEY_S:
			return INTENT_SAVE
		KEY_L:
			return INTENT_LOAD
	if camp_slot_for_key(keycode) != -1:
		return INTENT_TOGGLE_DEPLOYMENT
	return INTENT_NONE

func dialogue_key_intent(keycode: Key) -> String:
	match keycode:
		KEY_R:
			return INTENT_RESET
		KEY_N:
			return INTENT_NEXT_MISSION
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			return INTENT_CONFIRM
		KEY_Q, KEY_ESCAPE:
			return INTENT_CANCEL
	return INTENT_NONE

func camp_slot_for_key(keycode: Key) -> int:
	if keycode >= KEY_1 and keycode <= KEY_9:
		return int(keycode - KEY_1)
	return -1
