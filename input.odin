package main

import "odinlib:util"
import "core:log"
import "core:math"
import sdl "vendor:sdl3"

get_gamepad_state_sdl :: proc() -> (gamepad_state: util.Gamepad_State) {
    if game.sdl_gamepad == nil {
        if sdl.HasGamepad() {
            count: i32
            joystick_ids := sdl.GetGamepads(&count)
            if count == 0 {
                return 
            }
            // Just get first gamepad for now
            gamepad := sdl.OpenGamepad(joystick_ids[0])
            if gamepad != nil {
                log.debugf("%s is connected", sdl.GetGamepadName(gamepad))
                game.sdl_gamepad = gamepad
            }
        }
        if game.sdl_gamepad == nil {
            return 
        }
    } else {
        if !sdl.GamepadConnected(game.sdl_gamepad) {
            log.debugf("%s disconnected", sdl.GetGamepadName(game.sdl_gamepad))
            game.sdl_gamepad = nil
            return
        }
    }
    gamepad_state = util.Gamepad_State {
        axes={
            .LEFT_X=util.normalize_to_range(
                cast(f32)sdl.GetGamepadAxis(game.sdl_gamepad, .LEFTX),
                cast(f32)sdl.JOYSTICK_AXIS_MIN,
                cast(f32)sdl.JOYSTICK_AXIS_MAX,
                -1.0,
                1.0
            ),
            .LEFT_Y=util.normalize_to_range(
                cast(f32)sdl.GetGamepadAxis(game.sdl_gamepad, .LEFTY),
                cast(f32)sdl.JOYSTICK_AXIS_MIN,
                cast(f32)sdl.JOYSTICK_AXIS_MAX,
                -1.0,
                1.0
            ),
            .RIGHT_X=util.normalize_to_range(
                cast(f32)sdl.GetGamepadAxis(game.sdl_gamepad, .RIGHTX),
                cast(f32)sdl.JOYSTICK_AXIS_MIN,
                cast(f32)sdl.JOYSTICK_AXIS_MAX,
                -1.0,
                1.0
            ),
            .RIGHT_Y=util.normalize_to_range(
                cast(f32)sdl.GetGamepadAxis(game.sdl_gamepad, .RIGHTY),
                cast(f32)sdl.JOYSTICK_AXIS_MIN,
                cast(f32)sdl.JOYSTICK_AXIS_MAX,
                -1.0,
                1.0
            ),
            .TRIGGER_LEFT=util.normalize_to_range(
                cast(f32)sdl.GetGamepadAxis(game.sdl_gamepad, .LEFT_TRIGGER),
                cast(f32)sdl.JOYSTICK_AXIS_MIN,
                cast(f32)sdl.JOYSTICK_AXIS_MAX,
                -1.0,
                1.0
            ),
            .TRIGGER_RIGHT=util.normalize_to_range(
                cast(f32)sdl.GetGamepadAxis(game.sdl_gamepad, .RIGHT_TRIGGER),
                cast(f32)sdl.JOYSTICK_AXIS_MIN,
                cast(f32)sdl.JOYSTICK_AXIS_MAX,
                -1.0,
                1.0
            ),
        }
    }
    // buttons {{{
    if sdl.GetGamepadButton(game.sdl_gamepad, .SOUTH) {
        gamepad_state.buttons += {.SOUTH}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .EAST) {
        gamepad_state.buttons += {.EAST}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .NORTH) {
        gamepad_state.buttons += {.NORTH}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .WEST) {
        gamepad_state.buttons += {.WEST}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .START) {
        gamepad_state.buttons += {.START}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .BACK) {
        gamepad_state.buttons += {.SELECT}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .LEFT_STICK) {
        gamepad_state.buttons += {.THUMB_LEFT}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .RIGHT_STICK) {
        gamepad_state.buttons += {.THUMB_RIGHT}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .LEFT_SHOULDER) {
        gamepad_state.buttons += {.BUMPER_LEFT}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .RIGHT_SHOULDER) {
        gamepad_state.buttons += {.BUMPER_RIGHT}
    }
    // hats {{{
    if sdl.GetGamepadButton(game.sdl_gamepad, .DPAD_UP) {
        gamepad_state.hat += {.UP}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .DPAD_RIGHT) {
        gamepad_state.hat += {.RIGHT}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .DPAD_LEFT) {
        gamepad_state.hat += {.LEFT}
    }
    if sdl.GetGamepadButton(game.sdl_gamepad, .DPAD_DOWN) {
        gamepad_state.hat += {.DOWN}
    }
    return 
}

set_gamepad_rumble_sdl :: proc(weak, strong: f32) {
    if game.sdl_gamepad != nil {
        weak_ := cast(u16)(math.clamp(weak, 0.0, 1.0) * cast(f32)max(u16))
        strong_ := cast(u16)(math.clamp(strong, 0.0, 1.0) * cast(f32)max(u16))
        sdl.RumbleGamepad(game.sdl_gamepad, weak_, strong_, 5 * 1000)
    }
}
