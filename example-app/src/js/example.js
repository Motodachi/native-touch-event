import { NativeTouchEvent } from 'native-touch-event';

window.enable = () => {
    NativeTouchEvent.enable()
}

window.disable = () => {
    NativeTouchEvent.disable()
}

window.addListener = () => {
    NativeTouchEvent.addListener('touch', (result) => {
        console.log(result);
    });
}

window.removeAllListeners = () => {
    NativeTouchEvent.removeAllListeners()
}
