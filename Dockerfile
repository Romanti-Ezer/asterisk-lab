FROM andrius/asterisk:23-rc

# Install dependencies for downloading sound files
USER root

# Download and install Asterisk sound files during build
RUN cd /var/lib/asterisk/sounds && \
    curl -L -k -o sounds.tar.gz https://downloads.asterisk.org/pub/telephony/sounds/asterisk-core-sounds-en-ulaw-current.tar.gz && \
    tar xzf sounds.tar.gz && \
    rm sounds.tar.gz && \
    chown -R asterisk:asterisk /var/lib/asterisk/sounds

# Copy configuration files
COPY config/pjsip.conf /etc/asterisk/pjsip.conf
COPY config/extensions.conf /etc/asterisk/extensions.conf

# Set proper permissions
RUN chown asterisk:asterisk /etc/asterisk/pjsip.conf /etc/asterisk/extensions.conf

# Expose SIP and RTP ports
EXPOSE 5060/udp
EXPOSE 10000-10100/udp

# Switch back to asterisk user
USER asterisk

# Start Asterisk
CMD ["asterisk", "-f", "-vvvg", "-c"]
