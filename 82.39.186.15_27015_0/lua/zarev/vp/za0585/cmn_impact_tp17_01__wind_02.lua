-- oink.industries
-- lua source: lua/zarev/vp/za0585/cmn_impact_tp17_01__wind_02.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[28] = r5
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[10] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[18] = r10
			else
				K[18] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[20] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[28] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[10] = r11
			end
			if (not r12) then
				K[20] = 0
			end
			if (not r12) then
				K[8] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[24] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[29] = r12
			else
				K[29] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[25] = r12
			else
				K[25] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[24] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r9 * 2.0)
			r2 = floor(r12)
			r12 = (r6 * 2.0)
			r5 = floor(r12)
			r12 = (r3 + 0)
			r10 = (r2 < 0.0)
			r7 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.18000000715255737))
			r8 = (r2 > 0.0)
			r2 = (r8 and 1.0 or 0.0)
			r8 = (r11 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (r11 > 0.0)
			r11 = (r8 and 1.0 or 0.0)
			r8 = fma(r12, 2.8333334989017844, 0.70999997854232788)
			r15 = fma(r12, 2.8333334989017844, 0.70999997854232788)
			r16 = fma(r12, 2.8333334989017844, 0.70999997854232788)
			r12 = fma(r10, 0.18292680178845919, 1.2200000286102295)
			r17 = (0.0 - r7)
			r7 = (r17 + r2)
			r17 = (r4 + r9)
			r2 = (r9 + r6)
			r18 = (r4 + r6)
			r19 = (r5 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r14)
			r14 = (r19 + r11)
			r19 = (r5 > 0.0)
			r5 = (r19 and 1.0 or 0.0)
			r19 = fma(r17, 0.5, (-0.5))
			r17 = (r3 >= 0)
			r11 = (r17 and 1.0 or 0.0)
			r17 = fma(r2, 0.5, (-0.5))
			r2 = fma(r18, 0.5, (-0.5))
			r18 = fma(r10, 0.18292680178845919, 1.2200000286102295)
			r21 = fma(r10, 0.18292680178845919, 1.2200000286102295)
			r10 = (0.0 - r20)
			r20 = (r10 + r5)
			r10 = fma(r11, (-0.70999997854232788), 0.70999997854232788)
			r5 = (r3 >= 0.18000000715255737)
			r22 = (r5 and 1.0 or 0.0)
			r5 = (r19 * 0)
			r19 = (r17 * 0)
			r17 = (r2 * 0)
			r2 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = fma(r11, (-0.70999997854232788), 0.70999997854232788)
			r26 = fma(r11, (-0.70999997854232788), 0.70999997854232788)
			r27 = (0.0 - r22)
			r28 = fma(r11, r27, r11)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = (r20 * 0)
			r20 = fma(r8, r28, r25)
			r8 = fma(r15, r28, r26)
			r26 = (0.0 - r3)
			r15 = fma(r22, r26, r22)
			r22 = fma(r5, 2.0, 0)
			r5 = fma(r19, 2.0, 0)
			r19 = (r7 * 0)
			r7 = (r14 * 0)
			r14 = fma(r12, r15, r20)
			r20 = fma(r18, r15, r8)
			r18 = A.ScaleAttr[2]
			r8 = (r22 * r19)
			r12 = (r5 * r27)
			r26 = fma(r16, r28, r10)
			r28 = (r19 * r2)
			r19 = (r7 * r24)
			r10 = fma(r17, 2.0, 0)
			r17 = (r27 * r23)
			r27 = fma(r8, (-2.0), r22)
			r22 = fma(r12, (-2.0), r5)
			r5 = fma(r21, r15, r26)
			r15 = A.ScaleAttr[4]
			r26 = fma(r28, (-2.0), r2)
			r2 = fma(r19, (-2.0), r24)
			r19 = (r6 + (-0.5))
			r6 = (r10 * r7)
			r7 = (r4 + (-0.5))
			r4 = fma(r17, (-2.0), r23)
			r17 = A.ScaleAttr[3]
			r23 = (r9 + (-0.5))
			r9 = fma(r19, 0, r2)
			r2 = fma(r6, (-2.0), r10)
			r10 = fma(r7, 0, r26)
			r26 = fma(r23, 6.2831854820251465, r4)
			r4 = fma(r3, 1.3700000047683716, r20)
			r20 = (r1 + D[2][4])
			r23 = fma(r3, 1.3700000047683716, r14)
			r14 = fma(r3, 1.3700000047683716, r5)
			r3 = fma(r2, r1, r9)
			r2 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r5 = A.LocalVecAttr[3]
			r7 = fma(r27, r1, r10)
			r27 = (r4 * r18)
			r18 = fma(r22, r1, r26)
			r22 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r4 = (r20 * r20)
			r10 = sin(r3)
			K[16] = (r27 * D[3][3])
			r27 = cos(r7)
			r6 = sin(r7)
			r7 = (r4 * 9.9999997473787516e-05)
			r4 = cos(r3)
			r3 = (r13 * r23)
			r23 = cos(r18)
			r13 = sin(r18)
			r18 = (r14 * r17)
			r14 = (r7 * 0.5)
			r17 = (r14 * 0)
			r14 = (r7 * 0.5)
			r19 = (r14 * 1)
			K[11] = (r3 * D[3][2])
			r3 = (r7 * 0.5)
			r7 = (r3 * 0)
			r3 = fma(r20, r2, r7)
			K[19] = (0.0 - r10)
			K[15] = (r4 * r23)
			K[14] = (r18 * D[3][4])
			K[17] = (r4 * r27)
			r18 = (r27 * r23)
			r7 = (r6 * r13)
			r2 = (r27 * r13)
			r27 = (r6 * r23)
			K[22] = fma(r10, r18, r7)
			K[21] = (r4 * r13)
			K[7] = (r4 * r6)
			r6 = fma(r20, r9, r17)
			r17 = fma(r20, r5, r19)
			r20 = (0.0 - r27)
			K[27] = fma(r10, r2, r20)
			r20 = fma(r3, r15, r22)
			r3 = (0.0 - r2)
			K[12] = fma(r10, r27, r3)
			K[13] = fma(r10, r7, r18)
			r7 = fma(r6, r15, r1)
			r6 = (r20 * D[4][1])
			r1 = (r20 * D[6][1])
			r10 = (r20 * D[5][1])
			r20 = fma(r17, r15, r26)
			r15 = fma(r7, D[4][2], r6)
			r6 = fma(r7, D[5][2], r10)
			r10 = fma(r20, D[4][3], r15)
			r15 = fma(r7, D[6][2], r1)
			r1 = fma(r20, D[5][3], r6)
			K[26] = (r10 + D[4][4])
			K[9] = (r1 + D[5][4])
			r1 = fma(r20, D[6][3], r15)
			K[23] = (r1 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r8)
			r8 = (K[11] * r6)
			r6 = (r5 * K[19])
			r9 = fma(r8, K[15], r6)
			r6 = (K[14] * r7)
			r7 = (r5 * K[17])
			r10 = fma(r8, K[22], r7)
			r7 = fma(K[21], r6, r9)
			r9 = (r5 * K[7])
			r11 = fma(K[27], r6, r10)
			r10 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[12], r9)
			r9 = (0.0 + r11)
			r11 = (r10 * K[30])
			r12 = fma(0.0, r8, r7)
			r8 = fma(K[13], r6, r5)
			r5 = fma(r9, K[8], r11)
			r11 = (r10 * K[18])
			r7 = fma(0.0, r6, r12)
			r12 = (0.0 + r8)
			r8 = fma(r9, K[20], r11)
			r11 = (r7 + 1.0)
			r7 = fma(r12, K[29], r5)
			r5 = (r10 * K[28])
			r10 = fma(r12, K[25], r8)
			r8 = fma(K[26], r11, r7)
			r7 = fma(r9, K[10], r5)
			r5 = fma(K[9], r11, r10)
			r10 = (r8 * W[11][1])
			r9 = (r8 * W[10][1])
			r6 = (r8 * W[9][1])
			r13 = fma(r12, K[24], r7)
			r7 = (r8 * W[8][1])
			r8 = fma(r5, W[11][2], r10)
			r10 = fma(r5, W[10][2], r9)
			r9 = fma(r5, W[9][2], r6)
			r6 = fma(K[23], r11, r13)
			r13 = fma(r5, W[8][2], r7)
			r7 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[10][3], r10)
			r10 = fma(r6, W[9][3], r9)
			r9 = fma(r6, W[8][3], r13)
			r6 = (r7 + W[11][4])
			r7 = (r8 + W[10][4])
			r8 = (r10 + W[9][4])
			r10 = (r9 + W[8][4])
			r3 = r10
			r2 = r8
			r1 = r7
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

