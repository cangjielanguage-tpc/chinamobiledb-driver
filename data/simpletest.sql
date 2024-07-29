-- 大部分测试用例使用的表
CREATE TABLE IF NOT EXISTS simpletest1
(
    id varchar(255),
    updatetime timestamp without time zone,
    text1 text,
    CONSTRAINT simpletest1_pkey PRIMARY KEY (id)
);

-- 仓颉数据库类型测试用例使用的表
CREATE TABLE IF NOT EXISTS typetest1
(
    char1 char(255),
    varchar1 varchar(255),
    clob1 clob,
    blob1 blob,
    boolean1 boolean,
    tinyint1 tinyint,
    smallint1 smallint,
    integer1 integer,
    bigint1 bigint,
    real1 real,
    double1 double precision,
    date1 date,
    time1 time,
    timetz1 timetz,
    timestamp1 timestamp,
    interval1 interval
);
