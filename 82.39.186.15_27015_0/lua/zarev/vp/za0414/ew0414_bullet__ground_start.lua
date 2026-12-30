-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_bullet__ground_start.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r2 = fma(D[9][3], D[9][3], r7)
			r7 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r7)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r6 > 0.0)
			r6 = (r9 > 0.0)
			r13 = (r11 > 0.0)
			r14 = r9
			r9 = r11
			if r12 then
				r11 = rsq(r2)
				r14 = r11
			end
			r11 = (r8 + r5)
			r5 = r14
			if r6 then
				r8 = rsq(r7)
				r7 = r8
			else
				r7 = 0
			end
			r8 = r7
			if (not r6) then
				r8 = 0
			end
			K[26] = r8
			if r13 then
				r7 = rsq(r10)
				r10 = r7
			else
				r10 = 0
			end
			r7 = r10
			if r12 then
				r10 = (r14 * D[8][2])
				r2 = r10
			else
				r2 = 0
			end
			K[7] = r2
			if r6 then
				r2 = (r8 * D[8][1])
				K[9] = r2
			else
				K[9] = 0
			end
			if r6 then
				r2 = (r8 * D[9][1])
				K[32] = r2
			else
				K[32] = 0
			end
			if r12 then
				r2 = (r14 * D[9][2])
				r10 = r2
			else
				r10 = 0
			end
			K[10] = r10
			if r6 then
				r6 = (r8 * D[10][1])
				K[26] = r6
			end
			if r12 then
				r6 = (r14 * D[10][2])
				r5 = r6
			end
			K[8] = r5
			if (not r12) then
				K[8] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r12) then
				K[7] = 0
			end
			if (not r13) then
				r7 = 0
			end
			K[22] = r7
			if (not r13) then
				r9 = 0
			end
			K[28] = r9
			if r13 then
				r9 = (r7 * D[8][3])
				K[28] = r9
			end
			if r13 then
				r9 = (r7 * D[9][3])
				K[27] = r9
			else
				K[27] = 0
			end
			if r13 then
				r13 = (r7 * D[10][3])
				K[22] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[3]
			r7 = A.RandomAttr[2]
			r9 = (r4 + r7)
			r12 = (r7 + r13)
			r5 = (r4 + r13)
			r6 = fma(r9, 0.5, (-0.5))
			r9 = fma(r12, 0.5, (-0.5))
			r12 = fma(r5, 0.5, (-0.5))
			r5 = (r4 * 2.0)
			r14 = floor(r5)
			r5 = (r14 < 0.0)
			r8 = (r5 and 1.0 or 0.0)
			r5 = (r14 > 0.0)
			r14 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r10 = (r7 * 2.0)
			r2 = (r3 + (-0.10000000149011612))
			r15 = fma(r5, 5.9000002458691556, 0.60000002384185791)
			r16 = floor(r10)
			r10 = fma(r5, 9.4000004321336679, 0.25)
			r17 = fma(r5, 5.9000002458691556, 0.60000002384185791)
			r5 = (0.0 - r8)
			r8 = (r5 + r14)
			r14 = (r13 * 2.0)
			r5 = floor(r14)
			r14 = fma((-0.61305042884235827), r2, 1.190000057220459)
			r18 = fma((-0.61305042884235827), r2, 1.190000057220459)
			r19 = fma((-0.61305042884235827), r2, 1.190000057220459)
			r2 = (r3 + (-0.30000001192092896))
			r20 = (r3 + (-0.75999999046325684))
			r21 = (r9 * 0)
			r9 = fma(0, r2, 1.067389965057373)
			r22 = fma(0, r2, 1.067389965057373)
			r23 = fma(0, r2, 1.067389965057373)
			r2 = fma(0, r20, 1.067389965057373)
			r24 = (r16 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r6 * 0)
			r6 = (r16 > 0.0)
			r16 = (r6 and 1.0 or 0.0)
			r6 = fma(0, r20, 1.067389965057373)
			r26 = (r5 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r5 > 0.0)
			r5 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r25)
			r25 = (r26 + r16)
			r16 = fma(r21, 2.0, 0)
			r21 = (r12 * 0)
			r12 = fma(0, r20, 1.067389965057373)
			r20 = (r3 >= 0)
			r26 = (r20 and 1.0 or 0.0)
			r20 = (r3 >= 0.10000000149011612)
			r28 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r27)
			r27 = (r20 + r5)
			r20 = (r1 * (-0.014499555797527194))
			r5 = fma(r24, 2.0, 0)
			r24 = fma(r21, 2.0, 0)
			r21 = fma(r26, (-0.60000002384185791), 0.60000002384185791)
			r29 = fma(r26, (-0.25), 0.25)
			r30 = fma(r26, (-0.60000002384185791), 0.60000002384185791)
			r31 = (0.0 - r28)
			r32 = fma(r26, r31, r26)
			r26 = exp2(r20)
			r20 = fma(r15, r32, r21)
			r15 = (r3 >= 0.30000001192092896)
			r21 = (r15 and 1.0 or 0.0)
			r15 = fma(r17, r32, r30)
			r17 = fma(r10, r32, r29)
			r10 = (0.0 - r21)
			r29 = fma(r28, r10, r28)
			r28 = fma(r26, (-100.00009536752259), 100.00009536752259)
			r26 = (r8 * 0)
			r8 = (r1 + D[2][4])
			r1 = A.ScaleAttr[4]
			r10 = (r3 >= 0.75999999046325684)
			r32 = (r10 and 1.0 or 0.0)
			r10 = fma(r14, r29, r20)
			r20 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = fma(r19, r29, r15)
			r19 = fma(r18, r29, r17)
			r18 = (r25 * 1)
			r25 = (r27 * 0)
			r27 = (0.0 - r32)
			r29 = fma(r21, r27, r21)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = (r16 * r25)
			r27 = fma(r9, r29, r10)
			r9 = (r5 * r18)
			r10 = fma(r22, r29, r19)
			r19 = fma(r23, r29, r31)
			r31 = fma(r21, (-2.0), r16)
			r16 = fma(r9, (-2.0), r5)
			r5 = (r18 * r20)
			r18 = (r25 * r14)
			r25 = (r24 * r26)
			r9 = (r26 * r30)
			r26 = fma(r5, (-2.0), r20)
			r5 = fma(r25, (-2.0), r24)
			r25 = fma(r18, (-2.0), r14)
			r18 = fma(r9, (-2.0), r30)
			r30 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r24 = (0.0 - r3)
			r20 = fma(r32, r24, r32)
			r32 = fma(r2, r20, r27)
			r27 = fma(r6, r20, r10)
			r6 = fma(r12, r20, r19)
			r19 = (r13 + (-0.5))
			r13 = (r8 * (-0.18442457895482067))
			r12 = exp2(r13)
			r13 = fma((-7.8226830077428211), r12, 7.8226830077428211)
			r12 = (0.0 - r13)
			r13 = (r8 + r12)
			r12 = (r13 * 8.3333330021964311)
			r13 = (r12 * 0.0010000000474974513)
			r12 = (r13 * 0)
			r20 = (r13 * (-0.10000000149011612))
			r10 = (r13 * 0)
			r13 = (r8 * (-0.18442457895482067))
			r8 = exp2(r13)
			r13 = fma(r8, (-8.3333330021964311), 8.3333330021964311)
			r8 = fma(r19, 0, r18)
			r18 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r24 = fma(r13, r30, r12)
			r30 = A.ScaleAttr[2]
			r12 = fma(r13, r9, r20)
			r20 = A.ScaleAttr[3]
			r9 = fma(r13, r14, r10)
			r10 = (r4 + (-0.5))
			r4 = (r7 + (-0.5))
			r7 = fma(r3, 1.067389965057373, r27)
			r27 = fma(r4, 6.2831854820251465, r25)
			r25 = fma(r10, 0, r26)
			r26 = fma(r5, r28, r8)
			r5 = fma(r12, r1, r19)
			r12 = (r7 * r30)
			r7 = fma(r3, 1.067389965057373, r32)
			r32 = fma(r3, 1.067389965057373, r6)
			r3 = fma(r31, r28, r27)
			r31 = fma(r16, r28, r25)
			r16 = fma(r24, r1, r18)
			r24 = fma(r9, r1, r2)
			r1 = (r11 * r7)
			r11 = (r32 * r20)
			r20 = cos(r26)
			r32 = sin(r26)
			r26 = cos(r31)
			r7 = cos(r3)
			r2 = sin(r3)
			r3 = (r16 * D[6][1])
			r9 = (r16 * D[4][1])
			r18 = (r16 * D[5][1])
			r16 = fma(r5, D[6][2], r3)
			r3 = fma(r5, D[4][2], r9)
			r9 = fma(r5, D[5][2], r18)
			r5 = (r32 * r2)
			r18 = (r7 * r32)
			K[24] = (r26 * r32)
			r32 = (r20 * r2)
			K[25] = (r26 * r2)
			K[17] = sin(r31)
			K[23] = (r11 * D[3][4])
			r11 = (r20 * r7)
			K[20] = (r26 * r7)
			K[29] = (r26 * r20)
			r20 = fma(r24, D[4][3], r3)
			r3 = fma(r24, D[6][3], r16)
			r16 = (0.0 - r18)
			K[15] = fma(K[17], r32, r16)
			r16 = (0.0 - r32)
			K[13] = fma(K[17], r18, r16)
			r18 = fma(r24, D[5][3], r9)
			K[14] = fma(K[17], r11, r5)
			K[12] = fma(K[17], r5, r11)
			K[31] = (r1 * D[3][2])
			K[11] = (r12 * D[3][3])
			K[30] = (r20 + D[4][4])
			K[19] = (r18 + D[5][4])
			r18 = (K[30] * W[10][1])
			r20 = (K[30] * W[11][1])
			K[16] = (r3 + D[6][4])
			r3 = fma(K[19], W[10][2], r18)
			r18 = fma(K[19], W[11][2], r20)
			r20 = fma(K[16], W[10][3], r3)
			r3 = fma(K[16], W[11][3], r18)
			r18 = (r20 + W[10][4])
			r20 = (r3 + W[11][4])
			r3 = fma(0.0, r20, r18)
			r12 = fma(0.0, r18, r20)
			r18 = (1.0 / r12)
			r12 = (r3 * 0)
			r20 = (0.0 - r12)
			r12 = fma(r18, r20, 0)
			r20 = (0.0 - r12)
			r12 = (r3 + r20)
			r20 = (r18 * r12)
			r12 = (0.0 - W[18][2])
			r18 = fma(r20, W[18][4], r12)
			r12 = (1.0 / r18)
			r18 = (0.0 - W[18][3])
			r20 = fma(r12, r18, (-0.5))
			r12 = (r20 * 2)
			r20 = clamp(r12, 0.0, 1.0)
			K[18] = (r20 <= 0.0)
			if (not K[18]) then
			else
				K[21] = (W[18][2] * 5.0)
			end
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.10000000149011612, r6)
			r6 = (K[23] * r7)
			r7 = (K[31] * r8)
			r8 = (K[11] * r5)
			r5 = (r8 * K[29])
			r9 = fma(r7, K[24], r5)
			r5 = (r8 * K[15])
			r10 = (r8 * K[14])
			r11 = (0.0 * r8)
			r8 = fma(0.0, r7, r11)
			r11 = fma(r7, K[12], r5)
			r5 = fma(r7, K[13], r10)
			r10 = (0.0 - r6)
			r7 = fma(K[17], r10, r9)
			r10 = fma(K[25], r6, r11)
			r11 = (0.0 + r10)
			r10 = (0.0 + r7)
			r7 = (r11 * K[26])
			r9 = (r11 * K[32])
			r12 = (r11 * K[9])
			r11 = fma(K[20], r6, r5)
			r5 = fma(r10, K[10], r9)
			r9 = fma(r10, K[7], r12)
			r12 = fma(r10, K[8], r7)
			r7 = (0.0 + r11)
			r11 = fma(r7, K[28], r9)
			r9 = fma(r7, K[27], r5)
			r5 = fma(r7, K[22], r12)
			r12 = fma(0.0, r6, r8)
			r6 = (r12 + 1.0)
			r12 = fma(K[30], r6, r11)
			r11 = (r12 * W[0][1])
			r8 = fma(K[16], r6, r5)
			r5 = fma(K[19], r6, r9)
			r6 = (r12 * W[1][1])
			r9 = fma(r5, W[0][2], r11)
			r11 = fma(r5, W[1][2], r6)
			r6 = fma(r8, W[0][3], r9)
			r9 = fma(r8, W[1][3], r11)
			r11 = (r6 + W[0][4])
			r6 = (r9 + W[1][4])
			r9 = (r11 * W[7][1])
			r7 = (r11 * W[6][1])
			r11 = fma(r6, W[7][2], r9)
			r9 = (r12 * W[2][1])
			r10 = fma(r6, W[6][2], r7)
			r7 = fma(r5, W[2][2], r9)
			r9 = (r12 * W[3][1])
			r6 = fma(r8, W[2][3], r7)
			r7 = fma(r5, W[3][2], r9)
			r9 = (r6 + W[2][4])
			r6 = fma(r8, W[3][3], r7)
			r7 = (r9 + 0)
			r9 = fma(r7, W[7][3], r11)
			r11 = (r6 + W[3][4])
			r6 = fma(r7, W[6][3], r10)
			r10 = (r12 * W[11][1])
			r7 = (r12 * W[9][1])
			r13 = fma(r11, W[7][4], r9)
			r9 = (r12 * W[8][1])
			r12 = (1.0 / r13)
			r13 = fma(r5, W[11][2], r10)
			r10 = fma(r5, W[9][2], r7)
			r7 = fma(r5, W[8][2], r9)
			r9 = fma(r11, W[6][4], r6)
			r11 = fma(r8, W[11][3], r13)
			r13 = fma(r8, W[9][3], r10)
			r10 = fma(r8, W[8][3], r7)
			r8 = (r9 * r12)
			r12 = (r11 + W[11][4])
			r3 = r12
			r11 = (r13 + W[9][4])
			r13 = (r10 + W[8][4])
			r4 = r11
			r2 = r13
			r13 = (r8 * r12)
			r1 = r13
			if (not K[18]) then
			else
				r1 = K[21]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

