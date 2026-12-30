-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew408_rock__kira_line.lua
local H = ...
local abs = H.abs
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r2 = (r1 + 0)
			r5 = (r4 * 0)
			r6 = fma(r2, 0.125, r5)
			r5 = mn(0.0, r4)
			r2 = (r6 * 6.28318548)
			r7 = floor(r6)
			r8 = (r5 + (-0.0))
			r5 = clamp(r8, 0.0, 1.0)
			r8 = cos(r2)
			r2 = A.ScaleAttr[1]
			r9 = (0.0 - r7)
			r7 = (r6 + r9)
			r6 = fma(r8, 0.5, 0.5)
			r8 = (r7 >= 0.5)
			r9 = (r8 and 1.0 or 0.0)
			r8 = fma(r7, (-0.5), 1.0)
			r7 = fma(r6, (-0.5), 1.0)
			r6 = fma(r9, (-0.5), 0.5)
			r9 = abs(r8)
			r8 = (r9 + (-0.0))
			r9 = (r7 * 1)
			r7 = (0.0 - r6)
			r6 = (r7 + 1.0)
			r7 = (r5 + r2)
			r5 = fma(0, r8, r9)
			r8 = abs(r6)
			r6 = (r8 + (-0.0))
			r8 = fma(0, r6, r5)
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = A.RandomAttr[3]
			r5 = A.RandomAttr[2]
			r9 = (r4 * 2.0)
			r2 = floor(r9)
			r9 = (r6 * 2.0)
			r10 = floor(r9)
			r9 = (r5 * 2.0)
			r11 = floor(r9)
			r9 = (r2 < 0.0)
			r12 = (r9 and 1.0 or 0.0)
			r9 = (r2 > 0.0)
			r2 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.23000000417232513))
			r13 = (r10 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r3 + 0)
			r15 = (0.0 - r12)
			r12 = (r15 + r2)
			r15 = (r4 + r5)
			r2 = (r10 > 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = fma(0.4675323338266521, r9, 2.4800000190734863)
			r16 = fma(r13, 5.8695652145744495, 1.1299999952316284)
			r17 = (r11 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r13, (-3.2608695060634441), 1.1299999952316284)
			r13 = (r11 > 0.0)
			r11 = (r13 and 1.0 or 0.0)
			r13 = (r5 + r6)
			r19 = fma((-0.49350648998791941), r9, 0.37999999523162842)
			r9 = (r12 * 0)
			r12 = fma(r15, 0.5, (-0.5))
			r15 = (0.0 - r18)
			r18 = (r15 + r11)
			r15 = (0.0 - r14)
			r14 = (r15 + r10)
			r10 = (r4 + r6)
			r15 = fma(r13, 0.5, (-0.5))
			r13 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r21 = (r3 >= 0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(r10, 0.5, (-0.5))
			r10 = (r3 >= 0.23000000417232513)
			r23 = (r10 and 1.0 or 0.0)
			r10 = (r12 * 0)
			r12 = (r15 * 0)
			r15 = fma(r22, (-1.1299999952316284), 1.1299999952316284)
			r24 = fma(r22, (-1.1299999952316284), 1.1299999952316284)
			r25 = (r21 * 0)
			r21 = (0.0 - r23)
			r26 = fma(r22, r21, r22)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r10, 2.0, 0)
			r10 = fma(r12, 2.0, 0)
			r12 = fma(r25, 2.0, 0)
			r25 = fma(r16, r26, r15)
			r16 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r27 = fma(r17, r26, r24)
			r24 = (0.0 - r3)
			r26 = fma(r23, r24, r23)
			r23 = (r14 * 0)
			r14 = (r18 * 0)
			r18 = (r6 + (-0.5))
			r6 = fma(r19, r26, r27)
			r27 = (r12 * r9)
			r19 = (r9 * r20)
			r9 = (r23 * r11)
			r24 = (r22 * r14)
			r17 = (r14 * r13)
			r14 = (r10 * r23)
			r23 = fma(r27, (-2.0), r12)
			r27 = fma(r19, (-2.0), r20)
			r19 = fma(r9, (-2.0), r11)
			r9 = (r5 + (-0.5))
			r5 = fma(r17, (-2.0), r13)
			r13 = (r4 + (-0.5))
			r4 = fma(r14, (-2.0), r10)
			r14 = fma(r24, (-2.0), r22)
			r24 = (r16 * D[5][1])
			r22 = fma(r9, 0, r19)
			r9 = fma(r18, 0, r27)
			r27 = fma(r13, 0, r5)
			r5 = (r16 * D[6][1])
			r13 = (r16 * D[4][1])
			r16 = fma(r2, r26, r25)
			r2 = fma(r4, r1, r22)
			r4 = fma(r15, D[5][2], r24)
			r24 = A.ScaleAttr[2]
			r22 = fma(r14, r1, r27)
			r27 = fma(r23, r1, r9)
			r9 = fma(r15, D[6][2], r5)
			r5 = fma(r15, D[4][2], r13)
			r13 = fma(r3, 0, r6)
			r6 = sin(r2)
			r15 = cos(r2)
			r2 = (r8 * D[3][3])
			r1 = cos(r22)
			r23 = sin(r22)
			r22 = fma(r21, D[5][3], r4)
			r4 = cos(r27)
			r14 = fma(r3, 2.8399999141693115, r16)
			K[20] = sin(r27)
			r27 = (r8 * D[3][2])
			r8 = (r13 * r2)
			r13 = fma(r21, D[6][3], r9)
			r9 = fma(r21, D[4][3], r5)
			r21 = (r14 * r27)
			r27 = (r1 * r6)
			r14 = (r23 * r6)
			r6 = (r15 * r23)
			r5 = (r15 * r1)
			K[11] = (r8 * r24)
			K[10] = (r7 * r21)
			K[9] = (r22 + D[5][4])
			K[8] = (r4 * r1)
			K[17] = (r15 * r4)
			K[16] = (r23 * r4)
			r4 = (0.0 - r27)
			K[15] = fma(K[20], r6, r4)
			K[14] = fma(K[20], r5, r14)
			K[13] = (r13 + D[6][4])
			K[12] = (r9 + D[4][4])
			r9 = (0.0 - K[12])
			r13 = (r9 + W[17][1])
			r9 = (0.0 - K[9])
			r5 = (r9 + W[17][2])
			r9 = (0.0 - K[13])
			r14 = (r9 + W[17][3])
			r9 = (r13 * r13)
			r4 = fma(r5, r5, r9)
			r9 = fma(r14, r14, r4)
			r4 = rsq(r9)
			r9 = (r5 * r4)
			r5 = (r13 * r4)
			r13 = (r14 * r4)
			K[24] = (r9 * 0.60000002384185791)
			K[26] = (r5 * 0.60000002384185791)
			K[25] = (r13 * 0.60000002384185791)
			K[22] = (K[12] + K[26])
			r13 = (0.0 - W[17][1])
			r5 = (K[22] + r13)
			K[21] = (K[9] + K[24])
			r13 = (r5 * r5)
			K[18] = (K[13] + K[25])
			r5 = (0.0 - W[17][2])
			r9 = (K[21] + r5)
			r5 = fma(r9, r9, r13)
			r13 = (0.0 - W[17][3])
			r9 = (K[18] + r13)
			r13 = fma(r9, r9, r5)
			r9 = sqrt(r13)
			r13 = mn(r9, 5)
			K[23] = (r13 * 0.20000000000000001)
			K[19] = (0.0 - K[22])
			K[27] = (0.0 - K[21])
			K[7] = (0.0 - K[18])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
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
				r6 = 1
			end
			r8 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if r5 then
				r7 = 0.5
			else
				r7 = 0
			end
			r6 = r7
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r8)
			r8 = (K[11] * r5)
			r5 = (K[10] * r6)
			r6 = (0.0 - r8)
			r7 = (K[20] * r6)
			r6 = (K[8] * r8)
			r9 = (K[16] * r8)
			r8 = fma(K[17], r5, r7)
			r7 = fma(K[14], r5, r6)
			r6 = fma(K[15], r5, r9)
			r5 = (0.0 + r8)
			r8 = (0.0 + r7)
			r7 = (0.0 + r6)
			r6 = (r5 * W[12][1])
			r9 = (r5 * W[13][1])
			r10 = (r5 * W[14][1])
			r5 = fma(r8, W[12][2], r6)
			r6 = fma(r8, W[13][2], r9)
			r9 = fma(r8, W[14][2], r10)
			r10 = fma(r7, W[12][3], r5)
			r5 = fma(r7, W[13][3], r6)
			r6 = fma(r7, W[14][3], r9)
			r7 = (r10 + W[12][4])
			r10 = (r5 + W[13][4])
			r5 = (r6 + W[14][4])
			r6 = (K[12] + r7)
			r7 = (K[9] + r10)
			r10 = (K[13] + r5)
			r5 = (r6 + K[26])
			r6 = (r7 + K[24])
			r7 = (r10 + K[25])
			r10 = (K[19] + r5)
			r5 = (K[27] + r6)
			r6 = (K[7] + r7)
			r7 = fma(K[23], r10, K[22])
			r10 = fma(K[23], r5, K[21])
			r5 = fma(K[23], r6, K[18])
			r6 = (r7 * W[11][1])
			r9 = (r7 * W[10][1])
			r8 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = fma(r10, W[11][2], r6)
			r6 = fma(r10, W[10][2], r9)
			r9 = fma(r10, W[9][2], r8)
			r8 = fma(r10, W[8][2], r11)
			r10 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[10][3], r6)
			r6 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[8][3], r8)
			r5 = (r10 + W[11][4])
			r10 = (r7 + W[10][4])
			r7 = (r6 + W[9][4])
			r6 = (r9 + W[8][4])
			r4 = r6
			r3 = r7
			r1 = r10
			r2 = r5
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

