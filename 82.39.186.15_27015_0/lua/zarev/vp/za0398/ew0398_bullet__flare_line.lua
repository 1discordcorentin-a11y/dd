-- oink.industries
-- lua source: lua/zarev/vp/za0398/ew0398_bullet__flare_line.lua
local H = ...
local band = H.band
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = (r3 + 0)
			r2 = (r3 >= 0)
			r6 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0.2199999988079071)
			r7 = (r2 and 1.0 or 0.0)
			r2 = fma(r5, 2.2727272173097308, 0.20000000298023224)
			r8 = fma(r6, (-0.20000000298023224), 0.20000000298023224)
			r9 = (r3 + (-0.2199999988079071))
			r10 = fma(r6, (-0.10000000149011612), 0.10000000149011612)
			r11 = (r3 >= 0.40999999642372131)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r7)
			r13 = fma(r6, r11, r6)
			r6 = fma(r5, 4.0909091063028526, 0.10000000149011612)
			r5 = fma(0.78947388234231208, r9, 0.69999998807907104)
			r11 = (r3 + (-0.40999999642372131))
			r14 = fma((-3.8421052549024037), r9, 1)
			r9 = fma(r2, r13, r8)
			r8 = (r3 >= 0.6600000262260437)
			r2 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r12)
			r15 = fma(r7, r8, r7)
			r7 = fma(0.43999976634982035, r11, 0.85000002384185791)
			r8 = fma((-0.4799999618530319), r11, 0.27000001072883606)
			r11 = A.ScaleAttr[4]
			r16 = fma(r6, r13, r10)
			r10 = A.ScaleAttr[2]
			r6 = fma(r5, r15, r9)
			r5 = (0.0 - r2)
			r9 = fma(r12, r5, r12)
			r5 = (r3 + (-0.6600000262260437))
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = fma(r14, r15, r16)
			r16 = fma(r7, r9, r6)
			r7 = fma(0.11764713100909094, r5, 0.95999997854232788)
			r6 = (0.0 - r3)
			r15 = fma(r2, r6, r2)
			r2 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r13 = fma((-0.44117652214935071), r5, 0.15000000596046448)
			r5 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r19 = (r1 + D[2][4])
			r1 = fma(r8, r9, r12)
			r12 = fma(r7, r15, r16)
			r16 = (r19 * r19)
			r7 = fma(r13, r15, r1)
			r1 = fma(r3, 1, r12)
			r12 = (r16 * 0)
			r16 = fma(r3, 0, r7)
			r3 = (r4 * r1)
			r4 = (r12 * 0.5)
			r1 = (r4 * 0)
			r4 = (r12 * 0.5)
			r7 = (r4 * (-1))
			r4 = (r12 * 0.5)
			r12 = (r4 * 0)
			r4 = fma(r19, r2, r1)
			r1 = (r16 * r10)
			K[10] = (r3 * D[3][2])
			r3 = fma(r19, r6, r7)
			r7 = fma(r4, r11, r5)
			K[9] = (r1 * D[3][3])
			r1 = fma(r19, r14, r12)
			r19 = fma(r3, r11, r17)
			r3 = (r7 * D[4][1])
			r17 = (r7 * D[6][1])
			r14 = (r7 * D[5][1])
			r7 = fma(r1, r11, r18)
			r11 = fma(r19, D[4][2], r3)
			r3 = fma(r19, D[5][2], r14)
			r14 = fma(r19, D[6][2], r17)
			r17 = fma(r7, D[4][3], r11)
			r11 = fma(r7, D[5][3], r3)
			r3 = fma(r7, D[6][3], r14)
			K[11] = (r17 + D[4][4])
			K[7] = (r11 + D[5][4])
			K[8] = (r3 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[10] * r5)
			r5 = (K[9] * r8)
			r8 = (r9 * W[12][1])
			r7 = (r9 * W[13][1])
			r6 = (r9 * W[14][1])
			r9 = fma(r5, W[12][2], r8)
			r8 = fma(r5, W[13][2], r7)
			r7 = fma(r5, W[14][2], r6)
			r6 = fma(0.0, W[12][3], r9)
			r9 = fma(0.0, W[13][3], r8)
			r8 = (r6 + W[12][4])
			r6 = fma(0.0, W[14][3], r7)
			r7 = (r9 + W[13][4])
			r9 = (r8 + K[11])
			r8 = (r6 + W[14][4])
			r6 = (r7 + K[7])
			r7 = (r9 * W[0][1])
			r5 = (r8 + K[8])
			r8 = (r9 * W[1][1])
			r10 = (r9 * W[2][1])
			r11 = fma(r6, W[0][2], r7)
			r7 = (r9 * W[8][1])
			r12 = fma(r6, W[1][2], r8)
			r8 = fma(r6, W[2][2], r10)
			r10 = fma(r5, W[0][3], r11)
			r11 = (r9 * W[3][1])
			r13 = fma(r5, W[1][3], r12)
			r12 = fma(r5, W[2][3], r8)
			r8 = (r10 + W[0][4])
			r10 = fma(r6, W[3][2], r11)
			r11 = (r13 + W[1][4])
			r13 = (r12 + W[2][4])
			r12 = (r8 * W[7][1])
			r14 = fma(r5, W[3][3], r10)
			r10 = (r13 + 0.05000000074505806)
			r13 = fma(r11, W[7][2], r12)
			r12 = (r8 * W[6][1])
			r8 = (r14 + W[3][4])
			r14 = fma(r10, W[7][3], r13)
			r13 = fma(r11, W[6][2], r12)
			r12 = (r9 * W[11][1])
			r11 = (r9 * W[9][1])
			r9 = fma(r8, W[7][4], r14)
			r14 = fma(r10, W[6][3], r13)
			r13 = (1.0 / r9)
			r9 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[9][2], r11)
			r11 = fma(r6, W[8][2], r7)
			r7 = fma(r8, W[6][4], r14)
			r14 = fma(r5, W[11][3], r9)
			r9 = fma(r5, W[9][3], r12)
			r12 = fma(r5, W[8][3], r11)
			r5 = (r7 * r13)
			r13 = (r14 + W[11][4])
			r14 = (r9 + W[9][4])
			r9 = (r12 + W[8][4])
			r12 = (r5 * r13)
			r2 = r9
			r4 = r14
			r1 = r12
			r3 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

