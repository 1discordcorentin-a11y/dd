-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_bullet__rock.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[21] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[25] = r6
			else
				K[25] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[21] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r9 = (r3 + (-0.070000000298023224))
			r6 = floor(r10)
			r10 = (r3 + (-0.70999997854232788))
			r13 = (r2 * 2.0)
			r14 = fma(r9, (-0.64583332266192905), 1.1399999856948853)
			r15 = fma(r9, (-0.64583332266192905), 1.1399999856948853)
			r16 = fma(r9, (-0.64583332266192905), 1.1399999856948853)
			r9 = floor(r13)
			r13 = (r3 + (-0.77999997138977051))
			r17 = fma((-1.4285719151400069), r10, 1.0700000524520874)
			r18 = fma((-1.4285719151400069), r10, 1.0700000524520874)
			r19 = fma((-1.4285719151400069), r10, 1.0700000524520874)
			r10 = (r11 * 2.0)
			r20 = floor(r10)
			r10 = (r6 < 0.0)
			r21 = (r10 and 1.0 or 0.0)
			r10 = fma((-1.9999991485057127), r13, 0.97000002861022949)
			r22 = (r6 > 0.0)
			r6 = (r22 and 1.0 or 0.0)
			r22 = fma((-1.9999991485057127), r13, 0.97000002861022949)
			r23 = fma((-1.9999991485057127), r13, 0.97000002861022949)
			r13 = (r12 * 0.01745329238474369)
			r12 = (r9 < 0.0)
			r24 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r21)
			r21 = (r12 + r6)
			r6 = (r3 + (-0.55000001192092896))
			r12 = (r9 > 0.0)
			r9 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.85000002384185791))
			r25 = (r20 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r20 > 0.0)
			r20 = (r25 and 1.0 or 0.0)
			r25 = fma(1.5000007450582151, r6, 0.82999998331069946)
			r27 = fma(1.5000007450582151, r6, 0.82999998331069946)
			r28 = (r3 >= 0.070000000298023224)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(1.5000007450582151, r6, 0.82999998331069946)
			r6 = (r3 + (-0.92000001668930054))
			r30 = (0.0 - r26)
			r26 = (r30 + r20)
			r20 = (0.0 - r24)
			r24 = (r20 + r9)
			r20 = fma((-3), r12, 0.82999998331069946)
			r9 = fma(r29, (-1.1399999856948853), 1.1399999856948853)
			r30 = fma((-3), r12, 0.82999998331069946)
			r31 = fma((-3), r12, 0.82999998331069946)
			r12 = (r5 * 0)
			r5 = fma((-7.7500016763809834), r6, 0.62000000476837158)
			r32 = fma((-7.7500016763809834), r6, 0.62000000476837158)
			r33 = fma((-7.7500016763809834), r6, 0.62000000476837158)
			r6 = (r7 * 0.01745329238474369)
			r7 = (r3 >= 0.55000001192092896)
			r34 = (r7 and 1.0 or 0.0)
			r7 = (r1 * 0.042644297334865744)
			r35 = fma(r13, 2.0, 0)
			r13 = fma(r12, 2.0, 0)
			r12 = fma(r29, (-1.1399999856948853), 1.1399999856948853)
			r36 = fma(r29, (-1.1399999856948853), 1.1399999856948853)
			r37 = fma(r6, 2.0, 0)
			r6 = (0.0 - r34)
			r38 = fma(r29, r6, r29)
			r29 = (r26 * 0)
			r26 = (r3 >= 0.70999997854232788)
			r6 = (r26 and 1.0 or 0.0)
			r26 = fma(r14, r38, r12)
			r14 = exp2(r7)
			r7 = fma(r15, r38, r36)
			r15 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r39 = (0.0 - r6)
			r40 = fma(r34, r39, r34)
			r34 = (r3 >= 0.77999997138977051)
			r39 = (r34 and 1.0 or 0.0)
			r34 = fma(r16, r38, r9)
			r9 = A.ScaleAttr[4]
			r16 = (r24 * 1)
			r24 = fma(r25, r40, r26)
			r25 = (0.0 - r39)
			r26 = fma(r6, r25, r6)
			r25 = fma(r27, r40, r7)
			r27 = fma(r28, r40, r34)
			r28 = fma(r14, 33.33336512250753, (-33.33336512250753))
			r14 = (r13 * r29)
			r40 = fma(r17, r26, r24)
			r24 = (r35 * r16)
			r17 = (r21 * 1)
			r21 = fma(r18, r26, r25)
			r25 = fma(r19, r26, r27)
			r19 = fma(r14, (-2.0), r13)
			r13 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r27 = fma(r24, (-2.0), r35)
			r24 = A.LocalVecAttr[1]
			r35 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r34 = (r1 + D[2][4])
			r1 = (r3 >= 0.85000002384185791)
			r7 = (r1 and 1.0 or 0.0)
			r1 = (r37 * r17)
			r6 = (r16 * r15)
			r16 = (r17 * r12)
			r17 = (r29 * r36)
			r29 = (0.0 - r7)
			r38 = fma(r39, r29, r39)
			r39 = fma(r1, (-2.0), r37)
			r1 = fma(r6, (-2.0), r15)
			r6 = fma(r16, (-2.0), r12)
			r16 = (r3 >= 0.92000001668930054)
			r12 = (r16 and 1.0 or 0.0)
			r16 = fma(r17, (-2.0), r36)
			r36 = fma(r10, r38, r40)
			r40 = fma(r22, r38, r21)
			r21 = fma(r23, r38, r25)
			r25 = (r4 + (-0.5))
			r4 = (0.0 - r12)
			r38 = fma(r7, r4, r7)
			r7 = (r2 + (-0.5))
			r2 = (r11 + (-0.5))
			r11 = ((-0.029146317580716615) * r34)
			r4 = exp2(r11)
			r11 = fma((-49.498363421199251), r4, 49.498363421199251)
			r4 = (0.0 - r11)
			r11 = (r4 + r34)
			r4 = (r11 * 50.000047683761295)
			r11 = (r4 * 0)
			r4 = (r11 * 0)
			r23 = (r11 * (-1))
			r22 = (r11 * 0)
			r11 = ((-0.029146317580716615) * r34)
			r34 = exp2(r11)
			r11 = fma(r34, (-50.000047683761295), 50.000047683761295)
			r34 = fma(r11, r24, r4)
			r24 = A.ScaleAttr[2]
			r4 = (r3 >= 1)
			r3 = (r4 and 1.0 or 0.0)
			r4 = fma(r11, r35, r23)
			r23 = A.ScaleAttr[3]
			r35 = fma(r2, 6.2831854820251465, r6)
			r2 = fma(r30, r38, r40)
			r40 = (0.0 - r3)
			r30 = fma(r12, r40, r12)
			r40 = fma(r7, 6.2831854820251465, r16)
			r7 = fma(r31, r38, r21)
			r21 = fma(r25, 6.2831854820251465, r1)
			r25 = fma(r20, r38, r36)
			r20 = fma(r39, r28, r35)
			r39 = fma(r32, r30, r2)
			r32 = fma(r19, r28, r40)
			r19 = fma(r33, r30, r7)
			r33 = fma(r27, r28, r21)
			r28 = fma(r5, r30, r25)
			r5 = fma(r34, r9, r13)
			r13 = fma(r3, 0, r39)
			r39 = fma(r11, r18, r22)
			r18 = fma(r3, 0, r19)
			r19 = fma(r3, 0, r28)
			r28 = cos(r33)
			r3 = sin(r33)
			r33 = (r5 * D[6][1])
			r22 = cos(r20)
			r11 = (r5 * D[4][1])
			r34 = sin(r32)
			r25 = (r5 * D[5][1])
			r5 = cos(r32)
			r32 = (r13 * r24)
			r13 = fma(r4, r9, r14)
			r14 = fma(r39, r9, r26)
			r26 = (r18 * r23)
			r18 = (r8 * r19)
			r8 = sin(r20)
			K[19] = (r32 * D[3][3])
			r32 = fma(r13, D[4][2], r11)
			K[17] = (r22 * r3)
			r11 = fma(r13, D[5][2], r25)
			K[30] = (r18 * D[3][2])
			r18 = (r28 * r34)
			K[26] = (r22 * r34)
			r25 = (r34 * r3)
			K[24] = (r22 * r28)
			r34 = (r3 * r5)
			r3 = (r28 * r5)
			K[7] = (r22 * r5)
			K[28] = (r26 * D[3][4])
			K[9] = (0.0 - r8)
			r26 = fma(r14, D[5][3], r11)
			K[10] = fma(r8, r3, r25)
			K[12] = fma(r8, r25, r3)
			r3 = (0.0 - r18)
			K[14] = fma(r8, r34, r3)
			r3 = (0.0 - r34)
			K[16] = fma(r8, r18, r3)
			r18 = fma(r14, D[4][3], r32)
			r32 = fma(r13, D[6][2], r33)
			K[22] = (r18 + D[4][4])
			r18 = fma(r14, D[6][3], r32)
			K[18] = (r26 + D[5][4])
			K[15] = (r18 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r5)
			r5 = (K[30] * r8)
			r8 = (r6 * K[9])
			r9 = (K[28] * r7)
			r7 = (r6 * K[24])
			r10 = fma(r5, K[7], r8)
			r8 = (r6 * K[17])
			r11 = fma(r5, K[10], r7)
			r7 = fma(K[26], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[14], r8)
			r8 = fma(K[16], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r5 = fma(K[12], r9, r6)
			r6 = (0.0 + r8)
			r8 = (r11 * K[29])
			r10 = fma(0.0, r9, r7)
			r7 = (0.0 + r5)
			r5 = (r11 * K[8])
			r9 = fma(r6, K[23], r8)
			r8 = (r11 * K[27])
			r11 = (r10 + 1.0)
			r10 = fma(r6, K[25], r5)
			r5 = fma(r7, K[20], r9)
			r9 = fma(r6, K[11], r8)
			r6 = fma(r7, K[13], r10)
			r10 = fma(K[22], r11, r5)
			r5 = fma(r7, K[21], r9)
			r9 = fma(K[18], r11, r6)
			r6 = (r10 * W[9][1])
			r7 = (r10 * W[11][1])
			r8 = (r10 * W[10][1])
			r12 = (r10 * W[8][1])
			r10 = fma(K[15], r11, r5)
			r5 = fma(r9, W[9][2], r6)
			r6 = fma(r9, W[11][2], r7)
			r7 = fma(r9, W[10][2], r8)
			r8 = fma(r9, W[8][2], r12)
			r12 = fma(r10, W[9][3], r5)
			r5 = fma(r10, W[11][3], r6)
			r6 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[8][3], r8)
			r10 = (r12 + W[9][4])
			r12 = (r5 + W[11][4])
			r5 = (r6 + W[10][4])
			r6 = (r7 + W[8][4])
			r3 = r6
			r4 = r10
			r1 = r5
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

