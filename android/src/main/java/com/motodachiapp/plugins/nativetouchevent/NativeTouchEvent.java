package com.motodachiapp.plugins.nativetouchevent;

import com.getcapacitor.Logger;

public class NativeTouchEvent {

    public String echo(String value) {
        Logger.info("Echo", value);
        return value;
    }
}
