-- oink.industries
-- lua source: lua/zarev/vp/za0583/ew0583_bullet_up__smoke_deka_out.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r13 = (r5 > 0.0)
			r5 = r9
			if r11 then
				r9 = rsq(r2)
				r2 = r9
			else
				r2 = 0
			end
			r9 = r2
			if (not r11) then
				r9 = 0
			end
			K[29] = r9
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r13 then
				r14 = rsq(r10)
				r5 = r14
			end
			r14 = r5
			if r11 then
				r5 = (r9 * D[8][1])
				K[22] = r5
			else
				K[22] = 0
			end
			if r11 then
				r5 = (r9 * D[9][1])
				K[13] = r5
			else
				K[13] = 0
			end
			if r12 then
				r5 = (r8 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[17] = r10
			if r12 then
				r10 = (r8 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r7 + r6)
			K[26] = r5
			if r11 then
				r11 = (r9 * D[10][1])
				K[29] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[24] = r2
			if (not r12) then
				K[24] = 0
			end
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[17] = 0
			end
			if (not r13) then
				r14 = 0
			end
			K[18] = r14
			if r13 then
				r12 = (r14 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[11] = r2
			if r13 then
				r2 = (r14 * D[9][3])
				K[23] = r2
			else
				K[23] = 0
			end
			if r13 then
				r2 = (r14 * D[10][3])
				K[18] = r2
			end
			if (not r13) then
				K[11] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r12 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r8 = (r13 * D[6][1])
			r9 = (r13 * D[4][1])
			r5 = (r13 * D[5][1])
			r13 = (r4 + r12)
			r6 = fma(r2, D[6][2], r8)
			r8 = fma(r2, D[4][2], r9)
			r9 = fma(r2, D[5][2], r5)
			r2 = (r12 + r11)
			r5 = (r4 + r11)
			r7 = fma(r13, 0.5, (-0.5))
			r13 = fma(r2, 0.5, (-0.5))
			r2 = fma(r5, 0.5, (-0.5))
			r5 = (r4 * 2.0)
			r15 = floor(r5)
			r5 = (r15 < 0.0)
			r16 = (r5 and 1.0 or 0.0)
			r5 = (r15 > 0.0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r16)
			r16 = (r5 + r15)
			r15 = fma(r14, D[4][3], r8)
			r8 = fma(r14, D[6][3], r6)
			r6 = fma(r14, D[5][3], r9)
			r9 = (r12 * 2.0)
			r14 = floor(r9)
			r9 = (r3 + 0)
			r5 = (r7 * 0.052359879016876221)
			r7 = (r11 * 2.0)
			r17 = (r2 * 0.052359879016876221)
			r2 = floor(r7)
			r7 = fma(1.066666401757145, r9, 0.72000002861022949)
			r18 = fma(1.066666401757145, r9, 0.72000002861022949)
			r19 = fma(1.066666401757145, r9, 0.72000002861022949)
			r9 = (r3 + (-0.15000000596046448))
			r20 = (r14 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r14 > 0.0)
			r14 = (r20 and 1.0 or 0.0)
			r20 = (r3 + (-0.33000001311302185))
			r22 = (r3 + (-0.68000000715255737))
			r23 = fma(0.44444433406547701, r9, 0.87999999523162842)
			r24 = (r2 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(0.44444433406547701, r9, 0.87999999523162842)
			r26 = (r2 > 0.0)
			r2 = (r26 and 1.0 or 0.0)
			r26 = fma(0.44444433406547701, r9, 0.87999999523162842)
			r9 = (0.0 - r21)
			r21 = (r9 + r14)
			r14 = fma(r20, (-0.11428560724063613), 0.95999997854232788)
			r9 = fma(r20, (-0.11428560724063613), 0.95999997854232788)
			r27 = fma(r20, (-0.11428560724063613), 0.95999997854232788)
			r20 = (0.0 - r25)
			r25 = (r20 + r2)
			r2 = (r13 * 0.052359879016876221)
			r13 = fma(r22, (-0.62499997671693519), 0.92000001668930054)
			r20 = fma(r22, (-0.62499997671693519), 0.92000001668930054)
			r28 = fma(r22, (-0.62499997671693519), 0.92000001668930054)
			r22 = fma(r5, 2.0, 0.034906584769487381)
			r5 = fma(r2, 2.0, 0.034906584769487381)
			r2 = fma(r17, 2.0, 0.034906584769487381)
			r17 = (r3 >= 0)
			r29 = (r17 and 1.0 or 0.0)
			r17 = (r3 >= 0.15000000596046448)
			r30 = (r17 and 1.0 or 0.0)
			r17 = (r1 * (-0.029146317580716615))
			r1 = fma(r29, (-0.72000002861022949), 0.72000002861022949)
			r31 = fma(r29, (-0.72000002861022949), 0.72000002861022949)
			r32 = fma(r29, (-0.72000002861022949), 0.72000002861022949)
			r33 = (0.0 - r30)
			r34 = fma(r29, r33, r29)
			r33 = exp2(r17)
			r17 = fma(r18, r34, r1)
			r1 = (r25 * 1)
			r25 = fma(r7, r34, r31)
			r31 = fma(r19, r34, r32)
			r32 = (r3 >= 0.33000001311302185)
			r34 = (r32 and 1.0 or 0.0)
			r32 = (r16 * 1)
			r16 = fma(r33, (-50.000047683761295), 50.000047683761295)
			r33 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r7 = A.InitRotateAttr[3]
			r18 = (r21 * 0)
			r21 = (0.0 - r34)
			r29 = fma(r30, r21, r30)
			r30 = (r3 >= 0.68000000715255737)
			r21 = (r30 and 1.0 or 0.0)
			r30 = fma(r23, r29, r17)
			r23 = (0.0 - r21)
			r17 = fma(r34, r23, r34)
			r23 = fma(r24, r29, r25)
			r24 = fma(r26, r29, r31)
			r29 = (r5 * r1)
			r26 = (r18 * r33)
			r31 = fma(r14, r17, r30)
			r14 = fma(r9, r17, r23)
			r23 = fma(r27, r17, r24)
			r24 = (r22 * r18)
			r18 = (r1 * r19)
			r1 = fma(r29, (-2.0), r5)
			r29 = (r2 * r32)
			r5 = fma(r24, (-2.0), r22)
			r22 = fma(r26, (-2.0), r33)
			r26 = fma(r18, (-2.0), r19)
			r19 = fma(r29, (-2.0), r2)
			r2 = (r32 * r7)
			r32 = fma(r2, (-2.0), r7)
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r3)
			r2 = fma(r21, r7, r21)
			r7 = A.ScaleAttr[2]
			r21 = A.ScaleAttr[3]
			r29 = fma(r20, r2, r14)
			r14 = (r12 + (-0.5))
			r12 = (r4 + (-0.5))
			r4 = fma(r13, r2, r31)
			r13 = fma(r14, 6.2831854820251465, r26)
			r14 = fma(r12, 6.2831854820251465, r22)
			r12 = (r11 + (-0.5))
			r11 = fma(r28, r2, r23)
			r28 = fma(r12, 6.2831854820251465, r32)
			r32 = fma(r3, 0.72000002861022949, r29)
			r29 = fma(r1, r16, r13)
			r13 = fma(r5, r16, r14)
			r14 = fma(r19, r16, r28)
			r16 = fma(r3, 0.72000002861022949, r4)
			r4 = fma(r3, 0.72000002861022949, r11)
			r11 = (r32 * r7)
			r32 = (r10 * r16)
			r16 = (r4 * r21)
			K[16] = (r32 * D[3][2])
			K[28] = (r11 * D[3][3])
			K[27] = (r16 * D[3][4])
			r16 = cos(r14)
			r11 = cos(r13)
			r32 = cos(r29)
			r4 = sin(r13)
			r13 = sin(r29)
			r29 = sin(r14)
			K[25] = (r16 * r32)
			r14 = (r4 * r32)
			K[21] = (r16 * r4)
			r21 = (r11 * r13)
			r10 = (r4 * r13)
			K[20] = (r16 * r13)
			r13 = (r32 * r11)
			K[19] = (r16 * r11)
			K[10] = (0.0 - r29)
			K[7] = fma(r29, r13, r10)
			r11 = (0.0 - r21)
			K[30] = fma(r29, r14, r11)
			K[9] = fma(r29, r10, r13)
			r10 = (0.0 - r14)
			K[8] = fma(r29, r21, r10)
			K[15] = (r15 + D[4][4])
			K[12] = (r6 + D[5][4])
			K[14] = (r8 + D[6][4])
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[16] * r8)
			r8 = (K[28] * r5)
			r5 = (K[27] * r7)
			r7 = (r8 * K[10])
			r9 = (r8 * K[19])
			r10 = (r8 * K[21])
			r11 = fma(r6, K[25], r7)
			r7 = (0.0 * r8)
			r8 = fma(r6, K[7], r9)
			r9 = fma(0.0, r6, r7)
			r7 = fma(K[20], r5, r11)
			r11 = fma(r6, K[30], r10)
			r10 = fma(0.0, r5, r9)
			r9 = fma(K[8], r5, r8)
			r8 = (0.0 + r7)
			r7 = fma(K[9], r5, r11)
			r5 = (0.0 + r9)
			r9 = (r8 * K[22])
			r11 = (r8 * K[13])
			r6 = (r8 * K[29])
			r8 = fma(r5, K[17], r9)
			r9 = (0.0 + r7)
			r7 = fma(r5, K[26], r11)
			r11 = fma(r5, K[24], r6)
			r5 = fma(r9, K[11], r8)
			r8 = (r10 + 1.0)
			r10 = fma(r9, K[23], r7)
			r7 = fma(r9, K[18], r11)
			r11 = fma(K[15], r8, r5)
			r5 = fma(K[12], r8, r10)
			r10 = fma(K[14], r8, r7)
			r8 = (r11 * W[0][1])
			r7 = (r11 * W[1][1])
			r9 = fma(r5, W[0][2], r8)
			r8 = (r11 * W[2][1])
			r6 = fma(r5, W[1][2], r7)
			r7 = fma(r10, W[0][3], r9)
			r9 = fma(r5, W[2][2], r8)
			r8 = fma(r10, W[1][3], r6)
			r6 = (r7 + W[0][4])
			r7 = fma(r10, W[2][3], r9)
			r9 = (r8 + W[1][4])
			r8 = (r7 + W[2][4])
			r7 = (r11 * W[8][1])
			r12 = (r11 * W[3][1])
			r13 = (r11 * W[11][1])
			r14 = (r11 * W[9][1])
			r11 = fma(r5, W[3][2], r12)
			r12 = fma(r5, W[9][2], r14)
			r14 = fma(r5, W[8][2], r7)
			r7 = fma(r5, W[11][2], r13)
			r5 = (r8 + 0.69999998807907104)
			r8 = (r6 * W[7][1])
			r13 = (r6 * W[6][1])
			r6 = fma(r10, W[3][3], r11)
			r11 = fma(r9, W[7][2], r8)
			r8 = fma(r9, W[6][2], r13)
			r13 = fma(r10, W[11][3], r7)
			r7 = fma(r10, W[9][3], r12)
			r12 = fma(r10, W[8][3], r14)
			r14 = fma(r5, W[7][3], r11)
			r11 = fma(r5, W[6][3], r8)
			r8 = (r6 + W[3][4])
			r6 = fma(r8, W[7][4], r14)
			r14 = (1.0 / r6)
			r6 = (r13 + W[11][4])
			r13 = fma(r8, W[6][4], r11)
			r11 = (r13 * r14)
			r13 = (r11 * r6)
			r11 = (r7 + W[9][4])
			r7 = (r12 + W[8][4])
			r2 = r7
			r4 = r11
			r1 = r13
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

