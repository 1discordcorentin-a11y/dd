-- oink.industries
-- lua source: lua/zarev/vp/za0583/ew0583_bullet_up__smoke_deka.lua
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
				K[12] = r5
			else
				K[12] = 0
			end
			if r12 then
				r5 = (r8 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[16] = r10
			if r12 then
				r10 = (r8 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r7 + r6)
			K[15] = r5
			if r11 then
				r11 = (r9 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[26] = r2
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r12) then
				K[16] = 0
			end
			if (not r13) then
				r14 = 0
			end
			K[17] = r14
			if r13 then
				r12 = (r14 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[9] = r2
			if r13 then
				r2 = (r14 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r13 then
				r2 = (r14 * D[10][3])
				K[17] = r2
			end
			if (not r13) then
				K[9] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r14 = (r4 + r13)
			r12 = (r13 + r2)
			r11 = (r4 + r2)
			r8 = fma(r14, 0.5, (-0.5))
			r14 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r9 < 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r9 > 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r5)
			r5 = (r11 + r9)
			r11 = (r13 * 2.0)
			r9 = (r2 * 2.0)
			r6 = floor(r11)
			r11 = floor(r9)
			r9 = (r3 + (-0.0099999997764825821))
			r7 = (r14 * 0.034906584769487381)
			r14 = (r8 * 0.034906584769487381)
			r8 = (r12 * 0.034906584769487381)
			r12 = (r11 < 0.0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = fma(r9, 1.6666667039195704, 0.56000000238418579)
			r16 = (r11 > 0.0)
			r11 = (r16 and 1.0 or 0.0)
			r16 = fma(r9, 1.6666667039195704, 0.56000000238418579)
			r17 = fma(r9, 1.6666667039195704, 0.56000000238418579)
			r9 = (r6 < 0.0)
			r18 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.33000001311302185))
			r19 = (r6 > 0.0)
			r6 = (r19 and 1.0 or 0.0)
			r19 = (r3 + (-0.68000000715255737))
			r20 = (0.0 - r15)
			r15 = (r20 + r11)
			r20 = fma(r7, 2.0, 0.01745329238474369)
			r7 = fma((-0.11428560724063613), r9, 0.95999997854232788)
			r11 = fma((-0.11428560724063613), r9, 0.95999997854232788)
			r21 = fma((-0.11428560724063613), r9, 0.95999997854232788)
			r9 = fma((-1.1250000698491947), r19, 0.92000001668930054)
			r22 = fma((-1.1250000698491947), r19, 0.92000001668930054)
			r23 = fma((-1.1250000698491947), r19, 0.92000001668930054)
			r19 = (0.0 - r18)
			r18 = (r19 + r6)
			r6 = fma(r14, 2.0, 0.01745329238474369)
			r14 = fma(r8, 2.0, 0.01745329238474369)
			r8 = (r3 >= 0.0099999997764825821)
			r19 = (r8 and 1.0 or 0.0)
			r8 = (r3 >= 0.15999999642372131)
			r24 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.15999999642372131))
			r25 = fma(r19, (-0.56000000238418579), 0.56000000238418579)
			r26 = fma(r19, (-0.56000000238418579), 0.56000000238418579)
			r27 = fma(r19, (-0.56000000238418579), 0.56000000238418579)
			r28 = (0.0 - r24)
			r29 = fma(r19, r28, r19)
			r19 = fma(0.88235271430760276, r8, 0.81000000238418579)
			r28 = fma(0.88235271430760276, r8, 0.81000000238418579)
			r30 = fma(0.88235271430760276, r8, 0.81000000238418579)
			r8 = (r1 * (-0.029146317580716615))
			r31 = fma(r16, r29, r26)
			r26 = fma(r12, r29, r25)
			r12 = fma(r17, r29, r27)
			r17 = exp2(r8)
			r8 = (r3 >= 0.33000001311302185)
			r29 = (r8 and 1.0 or 0.0)
			r8 = (r15 * 1)
			r15 = fma(r17, (-50.000047683761295), 50.000047683761295)
			r17 = (0.0 - r29)
			r27 = fma(r24, r17, r24)
			r24 = (r3 >= 0.68000000715255737)
			r17 = (r24 and 1.0 or 0.0)
			r24 = (r18 * 0)
			r18 = fma(r19, r27, r26)
			r19 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r16 = (0.0 - r17)
			r32 = fma(r29, r16, r29)
			r29 = (r5 * 1)
			r5 = fma(r30, r27, r12)
			r30 = fma(r28, r27, r31)
			r28 = fma(r7, r32, r18)
			r18 = (r6 * r24)
			r7 = fma(r21, r32, r5)
			r21 = (r20 * r8)
			r5 = (r24 * r19)
			r24 = fma(r11, r32, r30)
			r30 = (r14 * r29)
			r11 = fma(r18, (-2.0), r6)
			r6 = fma(r21, (-2.0), r20)
			r21 = fma(r5, (-2.0), r19)
			r5 = (r8 * r26)
			r8 = fma(r30, (-2.0), r14)
			r30 = (r29 * r25)
			r29 = fma(r5, (-2.0), r26)
			r26 = (r1 + D[2][4])
			r1 = fma(r30, (-2.0), r25)
			r25 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r5 = A.LocalVecAttr[3]
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r3)
			r19 = fma(r17, r14, r17)
			r17 = fma(r9, r19, r28)
			r9 = fma(r22, r19, r24)
			r22 = fma(r23, r19, r7)
			r7 = (r13 + (-0.5))
			r13 = ((-0.074000599547213899) * r26)
			r23 = exp2(r13)
			r13 = fma((-19.495720694526682), r23, 19.495720694526682)
			r23 = (0.0 - r13)
			r13 = (r23 + r26)
			r23 = (r13 * 19.999995231629555)
			r13 = (r23 * 0)
			r23 = (r13 * 0)
			r19 = (r13 * (-1))
			r24 = (r13 * 0)
			r13 = ((-0.074000599547213899) * r26)
			r26 = exp2(r13)
			r13 = fma(r26, (-19.999995231629555), 19.999995231629555)
			r26 = (r2 + (-0.5))
			r2 = A.ScaleAttr[4]
			r28 = (r4 + (-0.5))
			r4 = fma(r13, r25, r23)
			r23 = A.ScaleAttr[3]
			r25 = fma(r7, 6.2831854820251465, r29)
			r7 = A.LocalPosAttr[1]
			r29 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r20 = fma(r26, 6.2831854820251465, r1)
			r26 = A.ScaleAttr[2]
			r1 = fma(r28, 6.2831854820251465, r21)
			r28 = fma(r13, r5, r24)
			r24 = fma(r6, r15, r25)
			r6 = fma(r11, r15, r1)
			r1 = fma(r8, r15, r20)
			r8 = fma(r13, r30, r19)
			r19 = fma(r3, 0.56000000238418579, r17)
			r17 = fma(r3, 0.56000000238418579, r22)
			r22 = fma(r3, 0.56000000238418579, r9)
			r9 = (r10 * r19)
			r10 = (r17 * r23)
			r17 = fma(r4, r2, r7)
			r4 = fma(r8, r2, r29)
			r29 = fma(r28, r2, r14)
			r2 = (r22 * r26)
			r26 = (r17 * D[6][1])
			r22 = (r17 * D[4][1])
			r14 = (r17 * D[5][1])
			K[19] = (r9 * D[3][2])
			r9 = fma(r4, D[6][2], r26)
			r26 = fma(r4, D[4][2], r22)
			K[13] = (r10 * D[3][4])
			r10 = cos(r1)
			r22 = sin(r1)
			r1 = sin(r6)
			K[10] = (r2 * D[3][3])
			r2 = cos(r6)
			r6 = cos(r24)
			r17 = sin(r24)
			r24 = fma(r4, D[5][2], r14)
			r14 = fma(r29, D[6][3], r9)
			r9 = fma(r29, D[5][3], r24)
			K[21] = (r10 * r2)
			r24 = (r1 * r6)
			K[30] = (r10 * r6)
			r4 = (r6 * r2)
			r6 = (r2 * r17)
			r2 = fma(r29, D[4][3], r26)
			r26 = (r1 * r17)
			K[20] = (r10 * r1)
			K[27] = fma(r22, r4, r26)
			K[18] = fma(r22, r26, r4)
			r4 = (0.0 - r6)
			K[28] = fma(r22, r24, r4)
			r4 = (0.0 - r24)
			K[14] = fma(r22, r6, r4)
			K[29] = (r10 * r17)
			K[11] = (0.0 - r22)
			K[25] = (r2 + D[4][4])
			K[24] = (r9 + D[5][4])
			K[23] = (r14 + D[6][4])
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
			r6 = (K[19] * r8)
			r8 = (K[13] * r7)
			r7 = (K[10] * r5)
			r5 = (r7 * K[21])
			r9 = (r7 * K[11])
			r10 = (r7 * K[20])
			r11 = fma(r6, K[30], r9)
			r9 = fma(r6, K[27], r5)
			r5 = fma(r6, K[28], r10)
			r10 = (0.0 * r7)
			r7 = fma(0.0, r6, r10)
			r10 = fma(K[29], r8, r11)
			r11 = fma(K[14], r8, r9)
			r9 = (0.0 + r10)
			r10 = fma(K[18], r8, r5)
			r5 = fma(0.0, r8, r7)
			r8 = (0.0 + r11)
			r11 = (r9 * K[22])
			r7 = (r9 * K[12])
			r6 = (0.0 + r10)
			r10 = fma(r8, K[16], r11)
			r11 = fma(r8, K[15], r7)
			r7 = (r9 * K[8])
			r9 = fma(r6, K[9], r10)
			r10 = (r5 + 1.0)
			r5 = fma(r8, K[26], r7)
			r8 = fma(r6, K[7], r11)
			r11 = fma(K[25], r10, r9)
			r9 = fma(r6, K[17], r5)
			r6 = fma(K[24], r10, r8)
			r8 = (r11 * W[0][1])
			r5 = fma(K[23], r10, r9)
			r10 = (r11 * W[1][1])
			r9 = fma(r6, W[0][2], r8)
			r8 = (r11 * W[2][1])
			r7 = fma(r6, W[1][2], r10)
			r10 = fma(r5, W[0][3], r9)
			r9 = fma(r6, W[2][2], r8)
			r8 = fma(r5, W[1][3], r7)
			r7 = (r10 + W[0][4])
			r10 = fma(r5, W[2][3], r9)
			r9 = (r8 + W[1][4])
			r8 = (r10 + W[2][4])
			r10 = (r11 * W[3][1])
			r12 = (r11 * W[11][1])
			r13 = (r11 * W[9][1])
			r14 = (r11 * W[8][1])
			r11 = fma(r6, W[3][2], r10)
			r10 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[9][2], r13)
			r13 = fma(r6, W[8][2], r14)
			r6 = (r7 * W[7][1])
			r14 = (r7 * W[6][1])
			r7 = (r8 + 0.69999998807907104)
			r8 = fma(r9, W[7][2], r6)
			r6 = fma(r5, W[3][3], r11)
			r11 = fma(r9, W[6][2], r14)
			r9 = fma(r7, W[7][3], r8)
			r8 = (r6 + W[3][4])
			r6 = fma(r8, W[7][4], r9)
			r9 = fma(r7, W[6][3], r11)
			r11 = (1.0 / r6)
			r6 = fma(r8, W[6][4], r9)
			r8 = fma(r5, W[11][3], r10)
			r10 = (r6 * r11)
			r6 = fma(r5, W[9][3], r12)
			r12 = fma(r5, W[8][3], r13)
			r5 = (r8 + W[11][4])
			r8 = (r6 + W[9][4])
			r6 = (r12 + W[8][4])
			r12 = (r10 * r5)
			r2 = r6
			r4 = r8
			r1 = r12
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

