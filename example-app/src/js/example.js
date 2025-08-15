import { NativeTouchEvent } from 'native-touch-event';

window.testEcho = () => {
    const inputValue = document.getElementById("echoInput").value;
    NativeTouchEvent.echo({ value: inputValue })
}
