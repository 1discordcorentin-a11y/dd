-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_impact__shock.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = (r1 < 0.0010000000474974513)
			r12 = A.EmtMat0Attr[1]
			r13 = A.EmtMat0Attr[2]
			r14 = A.EmtMat0Attr[3]
			r15 = A.EmtMat1Attr[1]
			r16 = A.EmtMat1Attr[2]
			r17 = A.EmtMat1Attr[3]
			r18 = ((-0.0072315623172004625) * r7)
			r19 = exp2(r18)
			r18 = fma((-199.49977013521845), r19, 199.49977013521845)
			r19 = (0.0 - r18)
			r18 = (r19 + r7)
			r19 = (r18 * 200.00019073504518)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * (-1))
			r21 = (r18 * 0)
			r18 = ((-0.0072315623172004625) * r7)
			r7 = exp2(r18)
			r18 = fma(r7, (-200.00019073504518), 200.00019073504518)
			r7 = fma(r18, r2, r19)
			r19 = fma(r18, r5, r20)
			r20 = fma(r18, r6, r21)
			r18 = (r1 * (-0.0072315623172004625))
			r21 = exp2(r18)
			r18 = fma((-199.49977013521845), r21, 199.49977013521845)
			r21 = (0.0 - r18)
			r18 = (r1 + r21)
			r21 = (r18 * 200.00019073504518)
			r18 = (r21 * 0)
			r21 = (r18 * 0)
			r22 = (r18 * (-1))
			r23 = (r18 * 0)
			r18 = (r1 * (-0.0072315623172004625))
			r1 = exp2(r18)
			r18 = fma(r1, (-200.00019073504518), 200.00019073504518)
			r1 = fma(r18, r5, r22)
			r22 = fma(r18, r6, r23)
			r23 = fma(r18, r2, r21)
			r21 = r23
			r23 = r1
			r1 = r22
			if r11 then
				r11 = (r2 * r2)
				r22 = fma(r5, r5, r11)
				r11 = fma(r6, r6, r22)
				r22 = rsq(r11)
				r11 = (r22 * r2)
				r2 = (r22 * r5)
				r5 = (r22 * r6)
				r6 = fma(r11, (-0.0010000000474974513), r7)
				r11 = fma(r2, (-0.0010000000474974513), r19)
				r2 = fma(r5, (-0.0010000000474974513), r20)
				r21 = r6
				r23 = r11
				r1 = r2
			end
			r2 = (0.0 - r21)
			r21 = (r7 + r2)
			r2 = (0.0 - r23)
			r23 = (r19 + r2)
			r2 = (0.0 - r1)
			r1 = (r20 + r2)
			r2 = (r21 * r12)
			r11 = (r21 * r15)
			r6 = (r21 * r8)
			r21 = fma(r23, r13, r2)
			r2 = fma(r23, r16, r11)
			r11 = fma(r1, r14, r21)
			r21 = fma(r23, r9, r6)
			r23 = fma(r1, r17, r2)
			r2 = (0.0 + r11)
			r11 = fma(r1, r10, r21)
			r21 = (0.0 + r23)
			r23 = (r2 * r2)
			r1 = (0.0 + r11)
			r11 = fma(r21, r21, r23)
			r23 = fma(r1, r1, r11)
			r11 = sqrt(r23)
			r23 = (r3 + 0)
			r6 = (r11 < 0.0010000000474974513)
			r11 = (r3 >= 0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.15000000596046448)
			r22 = (r11 and 1.0 or 0.0)
			r11 = r2
			r2 = r21
			r21 = r1
			if r6 then
				r6 = (r7 * r8)
				r1 = (r7 * r15)
				r18 = (r7 * r12)
				r24 = fma(r19, r9, r6)
				r6 = fma(r19, r16, r1)
				r1 = fma(r19, r13, r18)
				r18 = fma(r20, r10, r24)
				r24 = fma(r20, r17, r6)
				r6 = fma(r20, r14, r1)
				r1 = (0.0 + r18)
				r18 = (0.0 + r24)
				r24 = (0.0 + r6)
				r11 = r24
				r2 = r18
				r21 = r1
			end
			r1 = (r11 * r11)
			r18 = (r3 + (-0.15000000596046448))
			r24 = fma(r23, 9.0666667991214283, 0.5899999737739563)
			r6 = fma(r23, 9.0666667991214283, 0.5899999737739563)
			r23 = fma(r5, (-0.5899999737739563), 0.5899999737739563)
			r25 = fma(r5, (-0.5899999737739563), 0.5899999737739563)
			r26 = fma(r2, r2, r1)
			r1 = fma(3.6666656732559599, r18, 1.9500000476837158)
			r27 = (0.0 - r22)
			r28 = fma(r5, r27, r5)
			r5 = fma(3.6666656732559599, r18, 1.9500000476837158)
			r18 = (r3 + (-0.33000001311302185))
			r27 = (r3 >= 0.33000001311302185)
			r29 = (r27 and 1.0 or 0.0)
			r27 = fma(r21, r21, r26)
			r26 = (r3 >= 0.56999999284744263)
			r30 = (r26 and 1.0 or 0.0)
			r26 = rsq(r27)
			r27 = fma(r24, r28, r23)
			r24 = fma(r6, r28, r25)
			r28 = A.ScaleAttr[4]
			r6 = (0.0 - r29)
			r25 = fma(r22, r6, r22)
			r22 = fma(2.0416668788012711, r18, 2.6099998950958252)
			r6 = fma(2.0416668788012711, r18, 2.6099998950958252)
			r18 = (0.0 - r30)
			r23 = fma(r29, r18, r29)
			r29 = fma(r5, r25, r24)
			r24 = fma(r1, r25, r27)
			r27 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r5 = (r3 + (-0.56999999284744263))
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = A.ScaleAttr[2]
			K[12] = (r26 * r2)
			K[13] = (r26 * r21)
			r21 = fma(0.69767485056907874, r5, 3.0999999046325684)
			r2 = fma(0.69767485056907874, r5, 3.0999999046325684)
			r5 = fma(r6, r23, r29)
			r29 = (0.0 - r3)
			r6 = fma(r30, r29, r30)
			r29 = (0.0 - W[16][3])
			r30 = (K[12] * r29)
			K[8] = (r26 * r11)
			r26 = (0.0 - W[16][1])
			r11 = (K[13] * r26)
			r26 = fma(r22, r23, r24)
			r22 = fma(r21, r6, r5)
			r21 = (0.0 - W[16][2])
			r5 = (0.0 - r30)
			r30 = fma(K[13], r21, r5)
			r21 = (0.0 - W[16][2])
			r5 = (K[8] * r21)
			r21 = (0.0 - W[16][3])
			r23 = (0.0 - r11)
			r11 = fma(K[8], r21, r23)
			r21 = fma(r2, r6, r26)
			r2 = fma(r3, 3.4000000953674316, r22)
			r22 = (r30 * r30)
			r26 = fma(r7, r28, r27)
			r7 = A.EmtMat0Attr[4]
			r27 = (0.0 - W[16][1])
			r6 = (0.0 - r5)
			r5 = fma(K[12], r27, r6)
			r27 = fma(r3, 3.4000000953674316, r21)
			r3 = fma(r19, r28, r1)
			r1 = A.EmtMat1Attr[4]
			r19 = fma(r11, r11, r22)
			r22 = (r2 * r18)
			r18 = (r4 * r27)
			r4 = (r26 * r12)
			r12 = fma(r20, r28, r25)
			r28 = fma(r5, r5, r19)
			K[7] = (r22 * D[3][3])
			r22 = rsq(r28)
			r28 = fma(r3, r13, r4)
			r4 = A.EmtMat2Attr[4]
			K[14] = (r18 * D[3][2])
			r18 = (r26 * r15)
			r15 = (r26 * r8)
			r8 = fma(r12, r14, r28)
			r14 = fma(r3, r16, r18)
			K[9] = (r30 * r22)
			r30 = fma(r3, r9, r15)
			K[10] = (r8 + r7)
			r7 = fma(r12, r17, r14)
			K[17] = (r11 * r22)
			r11 = fma(r12, r10, r30)
			K[15] = (r5 * r22)
			K[16] = (r7 + r1)
			K[11] = (r11 + r4)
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
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r8 = (r6 ~= 0)
			r6 = r5
			if r7 then
				r6 = 0.5
			end
			r5 = r6
			if r8 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r5 = (-0.5)
			end
			if (not r8) then
				r9 = (-0.5)
			end
			r8 = fma(0.5, 0.69999998807907104, r9)
			r9 = fma(0.5, 0, r5)
			r5 = (K[7] * r8)
			r8 = (K[14] * r9)
			r9 = (r5 * K[8])
			r7 = (r5 * K[12])
			r6 = fma(r8, K[9], r9)
			r9 = (r5 * K[13])
			r5 = fma(r8, K[17], r7)
			r7 = (r6 + K[10])
			r6 = fma(r8, K[15], r9)
			r9 = (r5 + K[16])
			r5 = (0.0 + r7)
			r7 = (r6 + K[11])
			r6 = (0.0 + r9)
			r9 = (r5 * W[0][1])
			r8 = (r5 * W[1][1])
			r10 = (r5 * W[2][1])
			r11 = (0.0 + r7)
			r7 = (r5 * W[11][1])
			r12 = (r5 * W[9][1])
			r13 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r8)
			r8 = fma(r6, W[2][2], r10)
			r10 = (r5 * W[3][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r6, W[11][2], r7)
			r7 = fma(r11, W[0][3], r13)
			r13 = fma(r11, W[1][3], r9)
			r9 = fma(r11, W[2][3], r8)
			r8 = fma(r6, W[3][2], r10)
			r10 = fma(r6, W[9][2], r12)
			r12 = fma(r6, W[8][2], r14)
			r6 = (r7 + W[0][4])
			r7 = (r13 + W[1][4])
			r13 = (r9 + W[2][4])
			r9 = fma(r11, W[3][3], r8)
			r8 = fma(r11, W[11][3], r5)
			r5 = fma(r11, W[9][3], r10)
			r10 = (r6 * W[7][1])
			r14 = (r6 * W[6][1])
			r6 = (r13 + (-0.15000000596046448))
			r13 = (r9 + W[3][4])
			r9 = fma(r11, W[8][3], r12)
			r12 = (r8 + W[11][4])
			r8 = fma(r7, W[7][2], r10)
			r10 = fma(r7, W[6][2], r14)
			r14 = (r5 + W[9][4])
			r5 = (r9 + W[8][4])
			r9 = fma(r6, W[7][3], r8)
			r8 = fma(r6, W[6][3], r10)
			r10 = fma(r13, W[7][4], r9)
			r9 = fma(r13, W[6][4], r8)
			r13 = (1.0 / r10)
			r10 = (r9 * r13)
			r13 = (r10 * r12)
			r3 = r5
			r4 = r14
			r1 = r13
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

