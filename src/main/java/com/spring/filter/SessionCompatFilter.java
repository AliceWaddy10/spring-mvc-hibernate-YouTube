package com.spring.filter;

import java.io.IOException;
import javax.servlet.*;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Keeps compatibility between older session key names and the new ones.
 * Safe no-op if not needed.
 */
public class SessionCompatFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpSession session = request.getSession(false);

        if (session != null) {
            // Example: if old code used "user" but new code uses "loginUser"
            Object loginUser = session.getAttribute("loginUser");
            Object oldUser   = session.getAttribute("user");

            if (loginUser == null && oldUser != null) {
                session.setAttribute("loginUser", oldUser);
            }

            // Add more mappings here if you had old attribute names:
            // session.setAttribute("X", session.getAttribute("Y"));
        }

        chain.doFilter(req, res);
    }
}
