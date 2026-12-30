-- oink.industries
-- lua source: lua/zarev/vp/za0315/ew0315_ground__wind02_burst_red.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			K[8] = r9
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r11) then
				r5 = 0
			end
			K[22] = r5
			if r13 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r9 * D[8][1])
				K[22] = r10
			end
			if r11 then
				r10 = (r9 * D[9][1])
				K[17] = r10
			else
				K[17] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[14] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[13] = r10
			if r11 then
				r11 = (r9 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[25] = r2
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r12) then
				K[14] = 0
			end
			if (not r13) then
				r5 = 0
			end
			K[24] = r5
			if r13 then
				r12 = (r5 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[10] = r2
			if r13 then
				r2 = (r5 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r13 then
				r2 = (r5 * D[10][3])
				K[24] = r2
			end
			if (not r13) then
				K[10] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r12 = floor(r5)
			r5 = (r3 + 0)
			r11 = fma(r5, 7.3000006780028235, 0.70999997854232788)
			r8 = fma(r5, 7.3000006780028235, 0.70999997854232788)
			r9 = fma(r5, 7.3000006780028235, 0.70999997854232788)
			r5 = (r13 * 2.0)
			r10 = (r2 * 2.0)
			r6 = floor(r5)
			r5 = (r12 < 0.0)
			r7 = (r5 and 1.0 or 0.0)
			r5 = floor(r10)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.10000000149011612))
			r15 = (r3 + (-0.28999999165534973))
			r16 = (0.0 - r7)
			r7 = (r16 + r12)
			r12 = (r3 >= 0)
			r16 = (r12 and 1.0 or 0.0)
			r12 = fma(1.3157895417920145, r10, 1.440000057220459)
			r17 = fma(1.3157895417920145, r10, 1.440000057220459)
			r18 = fma(1.3157895417920145, r10, 1.440000057220459)
			r10 = fma(r15, 0.612902962206333, 1.690000057220459)
			r19 = fma(r15, 0.612902962206333, 1.690000057220459)
			r20 = fma(r15, 0.612902962206333, 1.690000057220459)
			r15 = (r3 + (-0.60000002384185791))
			r21 = (r6 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 0.10000000149011612)
			r23 = (r21 and 1.0 or 0.0)
			r21 = (r6 > 0.0)
			r6 = (r21 and 1.0 or 0.0)
			r21 = fma(r16, (-0.70999997854232788), 0.70999997854232788)
			r24 = (r5 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(r15, 0.30000002980232415, 1.8799999952316284)
			r26 = (r5 > 0.0)
			r5 = (r26 and 1.0 or 0.0)
			r26 = fma(r15, 0.30000002980232415, 1.8799999952316284)
			r27 = fma(r16, (-0.70999997854232788), 0.70999997854232788)
			r28 = fma(r16, (-0.70999997854232788), 0.70999997854232788)
			r29 = fma(r15, 0.30000002980232415, 1.8799999952316284)
			r15 = (0.0 - r23)
			r30 = fma(r16, r15, r16)
			r15 = (0.0 - r22)
			r22 = (r15 + r6)
			r6 = (0.0 - r25)
			r25 = (r6 + r5)
			r5 = (r4 + r13)
			r6 = (r4 + r2)
			r15 = fma(r11, r30, r21)
			r21 = (r13 + r2)
			r11 = (r1 * (-0.043943305035189187))
			r16 = (r3 >= 0.28999999165534973)
			r31 = (r16 and 1.0 or 0.0)
			r16 = fma(r5, 0.5, (-0.5))
			r5 = fma(r6, 0.5, (-0.5))
			r6 = fma(r8, r30, r27)
			r8 = fma(r21, 0.5, (-0.5))
			r21 = (r16 * 0)
			r16 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = (r3 >= 0.60000002384185791)
			r34 = (r33 and 1.0 or 0.0)
			r33 = exp2(r11)
			r11 = (0.0 - r31)
			r35 = fma(r23, r11, r23)
			r11 = (r8 * 0)
			r8 = fma(r9, r30, r28)
			r30 = A.ScaleAttr[2]
			r9 = (r5 * 0)
			r5 = (0.0 - r34)
			r28 = fma(r31, r5, r31)
			r5 = fma(r17, r35, r6)
			r6 = A.ScaleAttr[3]
			r17 = fma(r11, 2.0, (-0.034906584769487381))
			r11 = (r25 * 0)
			r25 = fma(r12, r35, r15)
			r12 = fma(r18, r35, r8)
			r8 = fma(r21, 2.0, 0)
			r21 = fma(r9, 2.0, 0)
			r9 = (r22 * 1)
			r22 = (r7 * 1)
			r7 = fma(r19, r28, r5)
			r5 = (r3 >= 1)
			r3 = (r5 and 1.0 or 0.0)
			r5 = (r17 * r11)
			r19 = fma(r10, r28, r25)
			r25 = fma(r20, r28, r12)
			r28 = (r11 * r27)
			r11 = (r8 * r9)
			r20 = (r21 * r22)
			r12 = (r9 * r16)
			r9 = (r22 * r32)
			r22 = (0.0 - r3)
			r10 = fma(r34, r22, r34)
			r34 = fma(r28, (-2.0), r27)
			r27 = fma(r11, (-2.0), r8)
			r8 = fma(r20, (-2.0), r21)
			r20 = fma(r12, (-2.0), r16)
			r16 = fma(r9, (-2.0), r32)
			r32 = fma(r24, r10, r19)
			r24 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r13 + (-0.5))
			r13 = fma(r33, (-33.33336512250753), 33.33336512250753)
			r33 = fma(r26, r10, r7)
			r7 = fma(r5, (-2.0), r17)
			r17 = fma(r24, 0.20943951606750488, r20)
			r24 = fma(r4, 0.20943951606750488, r16)
			r4 = fma(r2, 6.2831854820251465, r34)
			r2 = (r1 + D[2][4])
			r1 = fma(r3, 2, r33)
			r33 = fma(r29, r10, r25)
			r25 = A.ScaleAttr[4]
			r10 = fma(r27, r13, r17)
			r17 = fma(r8, r13, r24)
			r8 = fma(r7, r13, r4)
			r7 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r4 = A.LocalVecAttr[3]
			r24 = (r1 * r30)
			r1 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r29 = (r2 * r2)
			r34 = fma(r3, 2, r32)
			r32 = fma(r3, 2, r33)
			r3 = sin(r17)
			r33 = (r29 * 0)
			r29 = cos(r10)
			r16 = sin(r10)
			K[28] = (r24 * D[3][3])
			r24 = cos(r17)
			r17 = (r14 * r34)
			r14 = cos(r8)
			r34 = sin(r8)
			r8 = (r32 * r6)
			r32 = (r33 * 0.5)
			r6 = (r32 * 0)
			r32 = (r33 * 0.5)
			r10 = (r32 * (-1))
			r32 = (r33 * 0.5)
			r33 = (r32 * 0)
			K[21] = (r17 * D[3][2])
			K[29] = (r8 * D[3][4])
			K[30] = (r24 * r29)
			r8 = (r16 * r34)
			r17 = (r29 * r14)
			K[26] = (r24 * r14)
			K[27] = (0.0 - r3)
			K[9] = fma(r3, r17, r8)
			r32 = (r29 * r34)
			r29 = (r16 * r14)
			K[11] = (r24 * r34)
			r34 = fma(r2, r7, r6)
			K[15] = (r24 * r16)
			r24 = (0.0 - r29)
			K[12] = fma(r3, r32, r24)
			r24 = fma(r2, r13, r10)
			r10 = fma(r34, r25, r1)
			r1 = (0.0 - r32)
			K[20] = fma(r3, r29, r1)
			K[18] = fma(r3, r8, r17)
			r3 = fma(r2, r4, r33)
			r2 = fma(r24, r25, r30)
			r30 = (r10 * D[4][1])
			r24 = (r10 * D[6][1])
			r4 = fma(r3, r25, r27)
			r3 = (r10 * D[5][1])
			r10 = fma(r2, D[4][2], r30)
			r30 = fma(r2, D[5][2], r3)
			r3 = fma(r4, D[4][3], r10)
			r10 = fma(r2, D[6][2], r24)
			r2 = fma(r4, D[5][3], r30)
			K[16] = (r3 + D[4][4])
			r3 = fma(r4, D[6][3], r10)
			K[19] = (r2 + D[5][4])
			K[23] = (r3 + D[6][4])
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[28] * r8)
			r8 = (K[21] * r6)
			r6 = (r5 * K[27])
			r9 = (K[29] * r7)
			r7 = (r5 * K[30])
			r10 = fma(r8, K[26], r6)
			r6 = fma(r8, K[9], r7)
			r7 = fma(K[11], r9, r10)
			r10 = (r5 * K[15])
			r11 = fma(K[12], r9, r6)
			r6 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[20], r10)
			r10 = (0.0 + r11)
			r11 = (r6 * K[22])
			r12 = fma(0.0, r8, r7)
			r8 = fma(K[18], r9, r5)
			r5 = fma(r10, K[14], r11)
			r11 = (r6 * K[17])
			r7 = fma(0.0, r9, r12)
			r9 = (0.0 + r8)
			r8 = (r6 * K[8])
			r6 = fma(r10, K[13], r11)
			r11 = fma(r9, K[10], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r10, K[25], r8)
			r8 = fma(r9, K[7], r6)
			r6 = fma(K[16], r5, r11)
			r11 = fma(r9, K[24], r7)
			r7 = fma(K[19], r5, r8)
			r8 = (r6 * W[0][1])
			r9 = (r6 * W[2][1])
			r10 = fma(K[23], r5, r11)
			r5 = (r6 * W[1][1])
			r11 = (r6 * W[9][1])
			r12 = fma(r7, W[0][2], r8)
			r8 = fma(r7, W[2][2], r9)
			r9 = fma(r7, W[1][2], r5)
			r5 = (r6 * W[3][1])
			r13 = fma(r7, W[9][2], r11)
			r11 = fma(r10, W[0][3], r12)
			r12 = fma(r10, W[2][3], r8)
			r8 = fma(r10, W[1][3], r9)
			r9 = fma(r7, W[3][2], r5)
			r5 = fma(r10, W[9][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[2][4])
			r12 = (r8 + W[1][4])
			r8 = fma(r10, W[3][3], r9)
			r9 = (r5 + W[9][4])
			r5 = (r13 * W[7][1])
			r14 = (r11 + 0.10000000149011612)
			r11 = (r13 * W[6][1])
			r13 = (r8 + W[3][4])
			r8 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r11)
			r12 = (r6 * W[11][1])
			r11 = (r6 * W[8][1])
			r6 = fma(r14, W[7][3], r8)
			r8 = fma(r14, W[6][3], r5)
			r14 = fma(r7, W[11][2], r12)
			r12 = fma(r7, W[8][2], r11)
			r7 = fma(r13, W[7][4], r6)
			r6 = (1.0 / r7)
			r7 = fma(r13, W[6][4], r8)
			r13 = fma(r10, W[11][3], r14)
			r14 = fma(r10, W[8][3], r12)
			r10 = (r13 + W[11][4])
			r13 = (r14 + W[8][4])
			r14 = (r7 * r6)
			r7 = (r14 * r10)
			r2 = r13
			r3 = r9
			r1 = r7
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

