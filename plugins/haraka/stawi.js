'use strict';

const http = require('http');
const url = require('url');

exports.register = function () {
    this.cfg = this.config.get('stawi.ini', {
        booleans: [],
        loaded: (cfg) => {
            this.controlPlaneUrl = cfg.main.control_plane_url || 'http://localhost:7000';
            this.nodeId = cfg.main.node_id || 'haraka-01';
            this.heartbeatInterval = parseInt(cfg.main.heartbeat_interval || '30', 10);
        },
    });

    this.register_hook('mail', 'check_sender');
    this.register_hook('delivered', 'on_delivered');
    this.register_hook('deferred', 'on_deferred');
    this.register_hook('bounce', 'on_bounce');

    // Start heartbeat
    this._startHeartbeat();
};

exports.check_sender = function (next, connection, params) {
    const sender = params[0].address();
    const recipient = connection.transaction
        ? connection.transaction.rcpt_to.map((r) => r.address()).join(',')
        : '';

    this._policyCheck(sender, recipient, connection.remote.ip, '', '', (err, action, reason) => {
        if (err) {
            this.logwarn(`policy check failed: ${err.message}, allowing`);
            return next();
        }

        if (action === 'REJECT') {
            return next(DENY, reason);
        }
        if (action === 'DEFER') {
            return next(DENYSOFT, reason);
        }
        return next();
    });
};

exports.on_delivered = function (next, hmail, params) {
    this._reportEvent(hmail, 'sent', params);
    next();
};

exports.on_deferred = function (next, hmail, params) {
    this._reportEvent(hmail, 'deferred', params);
    next();
};

exports.on_bounce = function (next, hmail, error) {
    this._reportEvent(hmail, 'bounced', { error });
    next();
};

exports._policyCheck = function (sender, recipient, clientAddress, saslUsername, queueId, cb) {
    const body = JSON.stringify({
        sender,
        recipient,
        clientAddress,
        saslUsername,
        queueId,
    });

    this._rpc(
        '/deliverability.v1.AgentService/PolicyCheck',
        body,
        (err, resp) => {
            if (err) return cb(err);
            cb(null, resp.action || 'DUNNO', resp.reason || '');
        }
    );
};

exports._reportEvent = function (hmail, status, params) {
    const senderDomain = hmail.todo && hmail.todo.mail_from
        ? hmail.todo.mail_from.host
        : '';

    const events = [{
        mtaNodeId: this.nodeId,
        queueId: hmail.todo ? hmail.todo.uuid : '',
        senderDomain,
        status,
        responseText: params && params.error ? params.error.message : '',
    }];

    const body = JSON.stringify({ events });
    this._rpc('/deliverability.v1.AgentService/ReportDelivery', body, (err) => {
        if (err) {
            this.logwarn(`report delivery failed: ${err.message}`);
        }
    });
};

exports._rpc = function (path, body, cb) {
    const parsed = url.parse(this.controlPlaneUrl);

    const options = {
        hostname: parsed.hostname,
        port: parsed.port || 80,
        path,
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            'Content-Length': Buffer.byteLength(body),
        },
        timeout: 5000,
    };

    const req = http.request(options, (res) => {
        let data = '';
        res.on('data', (chunk) => { data += chunk; });
        res.on('end', () => {
            try {
                cb(null, JSON.parse(data));
            } catch (e) {
                cb(e);
            }
        });
    });

    req.on('error', cb);
    req.on('timeout', () => {
        req.destroy();
        cb(new Error('control plane request timeout'));
    });
    req.write(body);
    req.end();
};

exports._startHeartbeat = function () {
    setInterval(() => {
        const body = JSON.stringify({ nodeId: this.nodeId });
        this._rpc('/deliverability.v1.AgentService/Heartbeat', body, (err) => {
            if (err) {
                this.logwarn(`heartbeat failed: ${err.message}`);
            }
        });
    }, this.heartbeatInterval * 1000);
};
