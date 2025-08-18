import { NativeTouchEvent } from 'native-touch-event';

// Make functions globally accessible
window.enable = async () => {
    try {
        log('Enabling native touch events...');
        updateStatus('Enabling...');
        await NativeTouchEvent.enable();
        log('✅ Native touch events enabled successfully!');
        updateStatus('Touch Detection: ENABLED');
        log('Now touch anywhere on the screen to see events');
    } catch (error) {
        log('❌ Failed to enable native touch events: ' + error);
        updateStatus('Error: ' + error);
    }
}

window.enableStartOnly = async () => {
    try {
        log('Enabling native touch events (start only)...');
        updateStatus('Enabling (start only)...');
        await NativeTouchEvent.enable({ 
            config: {
                listenToStart: true,
                listenToMove: false,
                listenToEnd: false,
                listenToCancel: false
            }
        });
        log('✅ Native touch events enabled successfully! (start only)');
        updateStatus('Touch Detection: ENABLED (start only)');
        log('Now touch anywhere on the screen to see only start events');
    } catch (error) {
        log('❌ Failed to enable native touch events: ' + error);
        updateStatus('Error: ' + error);
    }
}

window.enableCustom = async () => {
    try {
        log('Enabling native touch events (custom config)...');
        updateStatus('Enabling (custom config)...');
        await NativeTouchEvent.enable({
            config: {
                listenToStart: true,
                listenToMove: true,
                listenToEnd: true,
                listenToCancel: false
            }
        });
        log('✅ Native touch events enabled successfully! (custom config)');
        updateStatus('Touch Detection: ENABLED (custom config)');
        log('Now touch anywhere on the screen to see start, move, and end events');
    } catch (error) {
        log('❌ Failed to enable native touch events: ' + error);
        updateStatus('Error: ' + error);
    }
}

window.disable = async () => {
    try {
        log('Disabling native touch events...');
        updateStatus('Disabling...');
        await NativeTouchEvent.disable();
        log('✅ Native touch events disabled successfully!');
        updateStatus('Touch Detection: DISABLED');
    } catch (error) {
        log('❌ Failed to disable native touch events: ' + error);
        updateStatus('Error: ' + error);
    }
}

window.addListener = () => {
    try {
        log('Adding touch event listener...');
        NativeTouchEvent.addListener('touch', (result) => {
            log(`👆 Touch Event: ${result.type} at (${result.x}, ${result.y}) - ID: ${result.id}`);
            if (result.pressure) log(`   Pressure: ${result.pressure}`);
            if (result.force) log(`   Force: ${result.force}`);
        });
        log('✅ Touch event listener added successfully!');
        updateStatus('Touch Detection: ENABLED + LISTENING');
    } catch (error) {
        log('❌ Failed to add touch event listener: ' + error);
        updateStatus('Error: ' + error);
    }
}

window.removeAllListeners = () => {
    try {
        log('Removing all touch event listeners...');
        NativeTouchEvent.removeAllListeners();
        log('✅ All touch event listeners removed successfully!');
        updateStatus('Touch Detection: ENABLED (no listeners)');
    } catch (error) {
        log('❌ Failed to remove touch event listeners: ' + error);
        updateStatus('Error: ' + error);
    }
}

// Log when the script loads
log('NativeTouchEvent example script loaded');
log('Plugin object:', NativeTouchEvent);
