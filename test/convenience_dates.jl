using TimeZones
using PlotlyBase.JSON

@testset "ZonedDateTime convenience constructors" begin
    base = ZonedDateTime(DateTime(2026, 4, 13), tz"UTC")
    y = collect(1:10)
    for zone in (tz"UTC", tz"Europe/Lisbon", tz"Europe/Warsaw")
        x = astimezone.(base .+ Hour.(0:9), Ref(zone))
        explicit = Plot(scatter(x=x, y=y, mode="lines+markers", name="times"))
        direct = Plot(x, y; mode="lines+markers", name="times")
        @test direct.data == explicit.data
        serialized = JSON.parse(JSON.json(direct))["data"][1]
        @test serialized == JSON.parse(JSON.json(explicit))["data"][1]
        @test serialized["x"] == string.(x)
        @test Plot(x, hcat(y,y)).data[2] == scatter(x=x,y=y)
        @test Plot(x).data[1] == scatter(x=1:10, y=x)
        @test line(x[1], x[2], 0, 1) == line(x0=x[1],x1=x[2],y0=0,y1=1)
    end
    for x in (Date(2026, 4, 13) .+ Day.(0:9), DateTime(2026,4,13) .+ Hour.(0:9))
        @test Plot(x,y).data[1] == scatter(x=x,y=y)
    end
end
